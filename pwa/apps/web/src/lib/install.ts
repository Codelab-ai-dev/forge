// Install state for the PWA. Imported first by main.tsx so the browser's
// `beforeinstallprompt` event is captured before React mounts.
import { useSyncExternalStore } from 'react';

export type InstallPlatform = 'ios' | 'android' | 'desktop' | 'other';

export interface NavigatorLike {
  userAgent: string;
  platform?: string;
  maxTouchPoints?: number;
}

/** iPadOS 13+ reports itself as a Mac; the touch points give it away. */
export function detectPlatform(nav: NavigatorLike): InstallPlatform {
  const ua = nav.userAgent;
  if (/iPhone|iPad|iPod/i.test(ua)) return 'ios';
  if (/Macintosh|MacIntel/i.test(ua + ' ' + (nav.platform ?? '')) && (nav.maxTouchPoints ?? 0) > 1) return 'ios';
  if (/Android/i.test(ua)) return 'android';
  if (/Windows|Macintosh|Mac OS X|CrOS|Linux|X11/i.test(ua)) return 'desktop';
  return 'other';
}

/** iOS browsers other than Safari (Chrome, Firefox, Edge on iOS). */
export function isIOSNonSafari(nav: NavigatorLike): boolean {
  return detectPlatform(nav) === 'ios' && /CriOS|FxiOS|EdgiOS|OPiOS/i.test(nav.userAgent);
}

export const DISMISS_KEY = 'forge.installCardDismissedAt';
export const DISMISS_DAYS = 30;
const DAY_MS = 86_400_000;

/** True when the card was dismissed within the last DISMISS_DAYS days. */
export function isDismissed(dismissedAt: number | null, now: number): boolean {
  if (dismissedAt == null || !Number.isFinite(dismissedAt)) return false;
  if (dismissedAt > now) return false; // clock went backwards: don't hide forever
  return now - dismissedAt < DISMISS_DAYS * DAY_MS;
}

export function shouldShowInstallCard(a: { installed: boolean; platform: InstallPlatform; dismissedAt: number | null; now: number }): boolean {
  return !a.installed && (a.platform === 'ios' || a.platform === 'android') && !isDismissed(a.dismissedAt, a.now);
}

export function readDismissedAt(): number | null {
  try {
    const raw = localStorage.getItem(DISMISS_KEY);
    return raw == null ? null : Number(raw);
  } catch {
    return null;
  }
}

export function dismissInstallCard(now = Date.now()): void {
  try {
    localStorage.setItem(DISMISS_KEY, String(now));
  } catch {
    /* storage unavailable: the card just shows again */
  }
}

export interface InstallState {
  installed: boolean;
  canPrompt: boolean;
  platform: InstallPlatform;
  isIOSNonSafari: boolean;
}

interface BeforeInstallPromptEvent extends Event {
  prompt: () => Promise<void>;
  userChoice: Promise<{ outcome: 'accepted' | 'dismissed' }>;
}

const hasWindow = typeof window !== 'undefined' && typeof navigator !== 'undefined';
let deferred: BeforeInstallPromptEvent | null = null;
let appInstalled = false;
const listeners = new Set<() => void>();

function isStandalone(): boolean {
  if (!hasWindow) return false;
  const iosStandalone = (navigator as Navigator & { standalone?: boolean }).standalone === true;
  const mq = typeof window.matchMedia === 'function' && window.matchMedia('(display-mode: standalone)').matches;
  return iosStandalone || mq;
}

function compute(): InstallState {
  if (!hasWindow) return { installed: false, canPrompt: false, platform: 'other', isIOSNonSafari: false };
  return {
    installed: appInstalled || isStandalone(),
    canPrompt: deferred != null,
    platform: detectPlatform(navigator),
    isIOSNonSafari: isIOSNonSafari(navigator),
  };
}

let snapshot: InstallState = compute();

function refresh() {
  const next = compute();
  if (next.installed === snapshot.installed && next.canPrompt === snapshot.canPrompt && next.platform === snapshot.platform) return;
  snapshot = next;
  listeners.forEach((l) => l());
}

if (hasWindow) {
  window.addEventListener('beforeinstallprompt', (e) => {
    e.preventDefault();
    deferred = e as BeforeInstallPromptEvent;
    refresh();
  });
  window.addEventListener('appinstalled', () => {
    appInstalled = true;
    deferred = null;
    refresh();
  });
  if (typeof window.matchMedia === 'function') {
    window.matchMedia('(display-mode: standalone)').addEventListener?.('change', refresh);
  }
}

function subscribe(l: () => void) {
  listeners.add(l);
  return () => listeners.delete(l);
}

/** Shows the browser's install dialog. Resolves true if the user accepted. */
export async function promptInstall(): Promise<boolean> {
  const ev = deferred;
  if (!ev) return false;
  deferred = null; // the event can be used once
  refresh();
  try {
    await ev.prompt();
    const choice = await ev.userChoice;
    return choice.outcome === 'accepted';
  } catch {
    return false;
  }
}

export function useInstallState(): InstallState & { prompt: () => Promise<boolean> } {
  const s = useSyncExternalStore(subscribe, () => snapshot, () => snapshot);
  return { ...s, prompt: promptInstall };
}
