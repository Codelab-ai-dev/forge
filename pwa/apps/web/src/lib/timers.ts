import { useEffect, useState } from 'react';
import { resyncPushSubscription } from './push.ts';
import { settings, useSettings, type DeviceSettings } from './settings.ts';

/** Re-renders every half second with the current instant. */
export function useNow(intervalMs = 500): Date {
  const [now, setNow] = useState(() => new Date());
  useEffect(() => {
    const id = setInterval(() => setNow(new Date()), intervalMs);
    return () => clearInterval(id);
  }, [intervalMs]);
  return now;
}

// ── Sound and vibration ─────────────────────────────────────────────────────

let audio: AudioContext | undefined;

/** Browsers only allow audio after a gesture; unlock it on the first tap. */
if (typeof window !== 'undefined') {
  const unlock = () => {
    try {
      audio ??= new AudioContext();
      void audio.resume();
    } catch {
      /* no audio available */
    }
  };
  window.addEventListener('pointerdown', unlock, { once: false, passive: true });
}

export type SoundTone = DeviceSettings['soundTone'];
export type VibrationPattern = DeviceSettings['vibrationPattern'];

/** Notes of each tone: [offset s, frequency Hz, duration s, wave]. */
export const TONE_PRESETS: Record<SoundTone, { notes: readonly (readonly [number, number, number])[]; wave: OscillatorType }> = {
  double: { notes: [[0, 880, 0.2], [0.25, 1175, 0.2]], wave: 'sine' },
  bell: { notes: [[0, 1568, 0.9], [0, 2349, 0.6]], wave: 'sine' },
  low: { notes: [[0, 220, 0.35], [0.4, 220, 0.35]], wave: 'triangle' },
};

export const VIBRATION_PATTERNS: Record<VibrationPattern, number[]> = {
  short: [200, 100, 200],
  long: [500, 150, 500, 150, 500],
};

/** Vibration pattern for the settings, or null when vibration is off. */
export function cuePattern(s: Pick<DeviceSettings, 'vibration' | 'vibrationPattern'>): number[] | null {
  return s.vibration ? VIBRATION_PATTERNS[s.vibrationPattern] : null;
}

/** Clamps a volume to 0–1 and scales it to a safe peak gain. */
export const cueGain = (volume: number) => Math.min(1, Math.max(0, volume)) * 0.8;

function playTone(tone: SoundTone, volume: number): void {
  const gainValue = cueGain(volume);
  if (!audio || audio.state !== 'running' || gainValue <= 0) return;
  const t = audio.currentTime;
  const preset = TONE_PRESETS[tone];
  for (const [offset, freq, dur] of preset.notes) {
    const osc = audio.createOscillator();
    const gain = audio.createGain();
    osc.type = preset.wave;
    osc.frequency.value = freq;
    gain.gain.setValueAtTime(0.0001, t + offset);
    gain.gain.exponentialRampToValueAtTime(Math.max(0.0002, gainValue / preset.notes.length ** 0.5), t + offset + 0.02);
    gain.gain.exponentialRampToValueAtTime(0.0001, t + offset + dur);
    osc.connect(gain).connect(audio.destination);
    osc.start(t + offset);
    osc.stop(t + offset + dur + 0.02);
  }
}

/** Plays one tone (for the settings "Probar" button); unlocks audio since it runs from a tap. */
export function previewCue(tone: SoundTone, volume: number): void {
  try {
    audio ??= new AudioContext();
    void audio.resume().then(() => playTone(tone, volume));
  } catch {
    /* no audio available */
  }
}

/** Vibration and a beep when a timer reaches a boundary while the app is open, per the device settings. */
export function timerCue(): void {
  const s = settings.get();
  const pattern = cuePattern(s);
  if (pattern) navigator.vibrate?.(pattern);
  if (s.sound) playTone(s.soundTone, s.soundVolume);
}

// Keep the push subscription alive on the server (cheap upsert at app start).
if (typeof window !== 'undefined') window.addEventListener('load', () => setTimeout(() => void resyncPushSubscription(), 3000), { once: true });

// ── Background alerts ───────────────────────────────────────────────────────

export type AlertKind = 'rest' | 'cardio';
const timers = new Map<AlertKind, ReturnType<typeof setTimeout>>();

export const notificationsSupported = () => typeof Notification !== 'undefined' && 'serviceWorker' in navigator;

/**
 * Shows a notification at [at] if the page is then in the background. With
 * the app on screen the timer UI cues instead. There is no push server, so
 * delivery depends on the browser keeping the page alive.
 */
export function scheduleAlert(kind: AlertKind, at: Date | null, title: string, body: string): void {
  clearTimeout(timers.get(kind));
  timers.delete(kind);
  if (!at || !settings.get().restNotifications || !notificationsSupported()) return;
  const delay = at.getTime() - Date.now();
  if (delay <= 0) return;
  timers.set(
    kind,
    setTimeout(async () => {
      timers.delete(kind);
      if (document.visibilityState === 'visible' || Notification.permission !== 'granted') return;
      const reg = await navigator.serviceWorker.getRegistration();
      await reg?.showNotification(title, { body, tag: `forge-${kind}`, icon: '/icon-192.png', badge: '/icon-192.png' });
    }, delay),
  );
}

export const cancelAlert = (kind: AlertKind) => scheduleAlert(kind, null, '', '');

export async function requestNotifications(): Promise<NotificationPermission> {
  if (!notificationsSupported()) return 'denied';
  return Notification.requestPermission();
}

// ── Screen wake lock ────────────────────────────────────────────────────────

/** Keeps the screen on while [active] (and the setting allows it). */
export function useWakeLock(active: boolean): void {
  const { keepAwake } = useSettings();
  useEffect(() => {
    if (!active || !keepAwake || !('wakeLock' in navigator)) return;
    let lock: WakeLockSentinel | null = null;
    let cancelled = false;
    const acquire = async () => {
      try {
        if (document.visibilityState === 'visible' && !cancelled) lock = await navigator.wakeLock.request('screen');
      } catch {
        /* denied (battery saver, unsupported) */
      }
    };
    const onVisible = () => void acquire();
    void acquire();
    document.addEventListener('visibilitychange', onVisible);
    return () => {
      cancelled = true;
      document.removeEventListener('visibilitychange', onVisible);
      void lock?.release();
    };
  }, [active, keepAwake]);
}
