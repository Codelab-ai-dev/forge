import type { PushConfigDto, PushSubscriptionRequest } from '@forge/domain';
import { useCallback, useEffect, useRef, useState } from 'react';
import { ApiError, get, NetworkError, post } from '../api/http.ts';
import { detectLocale, type Locale } from '../i18n/index.tsx';

// ── Pure helpers ────────────────────────────────────────────────────────────

/** Decodes a base64url string (VAPID key, subscription keys) to bytes. */
export function base64UrlToBytes(value: string): Uint8Array<ArrayBuffer> {
  const b64 = value.replace(/-/g, '+').replace(/_/g, '/').padEnd(Math.ceil(value.length / 4) * 4, '=');
  const raw = atob(b64);
  const out = new Uint8Array(new ArrayBuffer(raw.length));
  for (let i = 0; i < raw.length; i++) out[i] = raw.charCodeAt(i);
  return out;
}

/** Encodes bytes as unpadded base64url. */
export function bytesToBase64Url(bytes: ArrayBuffer | Uint8Array): string {
  const view = bytes instanceof Uint8Array ? bytes : new Uint8Array(bytes);
  let bin = '';
  for (const b of view) bin += String.fromCharCode(b);
  return btoa(bin).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

export function isIOSUserAgent(ua: string, maxTouchPoints = 0): boolean {
  // iPadOS 13+ reports a desktop Mac UA but has touch.
  return /iPhone|iPad|iPod/.test(ua) || (/Macintosh/.test(ua) && maxTouchPoints > 1);
}

export const isIOS = () => typeof navigator !== 'undefined' && isIOSUserAgent(navigator.userAgent, navigator.maxTouchPoints);

export function isStandalone(): boolean {
  if (typeof window === 'undefined') return false;
  const nav = navigator as Navigator & { standalone?: boolean };
  return nav.standalone === true || window.matchMedia?.('(display-mode: standalone)').matches === true;
}

export const pushSupported = () =>
  typeof window !== 'undefined' && 'serviceWorker' in navigator && 'PushManager' in window && typeof Notification !== 'undefined';

export type PushUiState =
  | 'loading'
  | 'unsupported'
  | 'ios-install'
  | 'denied'
  | 'server-disabled'
  | 'offline'
  | 'error'
  | 'on'
  | 'off';

export interface PushInputs {
  supported: boolean;
  ios: boolean;
  standalone: boolean;
  permission: NotificationPermission | 'unsupported';
  /** null while the server config is not known yet. */
  serverEnabled: boolean | null;
  subscribed: boolean;
  failure: 'offline' | 'error' | null;
  loading: boolean;
}

/** Which state the push toggle is in, by priority. */
export function derivePushState(i: PushInputs): PushUiState {
  if (i.ios && !i.standalone) return 'ios-install';
  if (!i.supported) return 'unsupported';
  if (i.permission === 'denied') return 'denied';
  if (i.loading) return 'loading';
  if (i.failure === 'offline') return 'offline';
  if (i.failure === 'error') return 'error';
  if (i.serverEnabled === false) return 'server-disabled';
  return i.subscribed && i.permission === 'granted' ? 'on' : 'off';
}

// ── Subscription logic ──────────────────────────────────────────────────────

export const fetchPushConfig = () => get<PushConfigDto>('/api/push/config');

async function registration(): Promise<ServiceWorkerRegistration> {
  return navigator.serviceWorker.ready;
}

export function toRequest(sub: PushSubscription, locale: Locale): PushSubscriptionRequest {
  const json = sub.toJSON();
  const p256dh = json.keys?.p256dh ?? bytesToBase64Url(sub.getKey('p256dh') ?? new ArrayBuffer(0));
  const auth = json.keys?.auth ?? bytesToBase64Url(sub.getKey('auth') ?? new ArrayBuffer(0));
  return { endpoint: sub.endpoint, keys: { p256dh, auth }, locale };
}

/** Upserts the subscription on the server. */
export const uploadSubscription = (sub: PushSubscription, locale: Locale = detectLocale()) =>
  post<{ ok: true }>('/api/push/subscriptions', toRequest(sub, locale));

/** Must run from a user gesture (permission prompt). Throws on denial. */
export async function enablePush(locale: Locale): Promise<void> {
  const permission = await Notification.requestPermission();
  if (permission !== 'granted') throw new PushDenied();
  const config = await fetchPushConfig();
  if (!config.enabled || !config.publicKey) throw new PushServerDisabled();
  const reg = await registration();
  let sub = await reg.pushManager.getSubscription();
  if (!sub) sub = await reg.pushManager.subscribe({ userVisibleOnly: true, applicationServerKey: base64UrlToBytes(config.publicKey) });
  await uploadSubscription(sub, locale);
}

export async function disablePush(): Promise<void> {
  const reg = await registration();
  const sub = await reg.pushManager.getSubscription();
  if (!sub) return;
  const endpoint = sub.endpoint;
  await sub.unsubscribe();
  try {
    await post('/api/push/subscriptions/remove', { endpoint });
  } catch (e) {
    // The browser side is already gone; the server drops dead endpoints on its next push (404/410).
    if (!(e instanceof NetworkError)) throw e;
  }
}

export const sendPushTest = () => post<{ sent: number }>('/api/push/test');

export class PushDenied extends Error {}
export class PushServerDisabled extends Error {}

let resynced = false;
/** Cheap upsert of an existing subscription so the server keeps it; silent on any failure. */
export async function resyncPushSubscription(): Promise<void> {
  if (resynced || !pushSupported() || Notification.permission !== 'granted') return;
  try {
    const sub = await (await registration()).pushManager.getSubscription();
    if (!sub) return;
    await uploadSubscription(sub);
    resynced = true;
  } catch {
    /* offline or signed out: tried again next start */
  }
}

// ── React hook ──────────────────────────────────────────────────────────────

export interface PushController {
  state: PushUiState;
  busy: boolean;
  toggle: (on: boolean) => Promise<void>;
  retry: () => void;
  test: () => Promise<'sent' | 'none' | 'failed'>;
}

const failureOf = (e: unknown): 'offline' | 'error' => (e instanceof NetworkError ? 'offline' : 'error');

export function usePush(locale: Locale): PushController {
  const [subscribed, setSubscribed] = useState(false);
  const [serverEnabled, setServerEnabled] = useState<boolean | null>(null);
  const [failure, setFailure] = useState<'offline' | 'error' | null>(null);
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [permission, setPermission] = useState<NotificationPermission | 'unsupported'>(() =>
    typeof Notification === 'undefined' ? 'unsupported' : Notification.permission,
  );
  const [nonce, setNonce] = useState(0);
  const alive = useRef(true);
  useEffect(() => {
    alive.current = true;
    return () => {
      alive.current = false;
    };
  }, []);

  const supported = pushSupported();
  useEffect(() => {
    if (!supported) return void setLoading(false);
    let cancelled = false;
    setLoading(true);
    void (async () => {
      try {
        const sub = await (await registration()).pushManager.getSubscription();
        if (cancelled) return;
        setSubscribed(sub !== null);
        setPermission(Notification.permission);
        const config = await fetchPushConfig();
        if (cancelled) return;
        setServerEnabled(config.enabled);
        setFailure(null);
        if (sub && config.enabled && Notification.permission === 'granted') void uploadSubscription(sub, locale).catch(() => undefined);
      } catch (e) {
        if (!cancelled) setFailure(failureOf(e));
      } finally {
        if (!cancelled) setLoading(false);
      }
    })();
    return () => {
      cancelled = true;
    };
  }, [supported, locale, nonce]);

  const toggle = useCallback(
    async (on: boolean) => {
      setBusy(true);
      try {
        if (on) await enablePush(locale);
        else await disablePush();
        setSubscribed(on);
        setFailure(null);
      } catch (e) {
        if (e instanceof PushDenied) setPermission('denied');
        else if (e instanceof PushServerDisabled) setServerEnabled(false);
        else setFailure(e instanceof ApiError || e instanceof NetworkError ? failureOf(e) : 'error');
      } finally {
        setPermission(typeof Notification === 'undefined' ? 'unsupported' : Notification.permission);
        if (alive.current) setBusy(false);
      }
    },
    [locale],
  );

  const test = useCallback(async () => {
    try {
      const { sent } = await sendPushTest();
      return sent > 0 ? 'sent' : 'none';
    } catch {
      return 'failed';
    }
  }, []);

  const state = derivePushState({
    supported,
    ios: isIOS(),
    standalone: isStandalone(),
    permission,
    serverEnabled,
    subscribed,
    failure,
    loading,
  });
  return { state, busy, toggle, retry: () => setNonce((n) => n + 1), test };
}
