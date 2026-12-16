import { useSyncExternalStore } from 'react';

/** Device preferences (not synced: they depend on the phone and browser). */
export interface DeviceSettings {
  /** In-page background notification when a rest or interval ends (needs permission). */
  restNotifications: boolean;
  keepAwake: boolean;
  /** Beep when a timer reaches a boundary with the app on screen. */
  sound: boolean;
  /** 0–1. */
  soundVolume: number;
  soundTone: 'double' | 'bell' | 'low';
  /** Vibration where the browser supports it (not iOS Safari). */
  vibration: boolean;
  vibrationPattern: 'short' | 'long';
  /** Side of the screen for the live session's thumb controls. */
  handedness: 'right' | 'left';
}

const KEY = 'forge.settings.v1';
const defaults: DeviceSettings = {
  restNotifications: false,
  keepAwake: true,
  sound: true,
  soundVolume: 0.6,
  soundTone: 'double',
  vibration: true,
  vibrationPattern: 'short',
  handedness: 'right',
};

const TONES = ['double', 'bell', 'low'] as const;
const PATTERNS = ['short', 'long'] as const;
const HANDS = ['right', 'left'] as const;

const pick = <T extends string>(v: unknown, allowed: readonly T[], fallback: T): T => (allowed as readonly unknown[]).includes(v) ? (v as T) : fallback;
const bool = (v: unknown, fallback: boolean) => (typeof v === 'boolean' ? v : fallback);

/** Merges stored (possibly old or corrupt) settings over the defaults, dropping invalid values. */
export function normalizeSettings(raw: unknown): DeviceSettings {
  const r = (typeof raw === 'object' && raw !== null ? raw : {}) as Record<string, unknown>;
  const vol = typeof r.soundVolume === 'number' && Number.isFinite(r.soundVolume) ? Math.min(1, Math.max(0, r.soundVolume)) : defaults.soundVolume;
  return {
    restNotifications: bool(r.restNotifications, defaults.restNotifications),
    keepAwake: bool(r.keepAwake, defaults.keepAwake),
    sound: bool(r.sound, defaults.sound),
    soundVolume: vol,
    soundTone: pick(r.soundTone, TONES, defaults.soundTone),
    vibration: bool(r.vibration, defaults.vibration),
    vibrationPattern: pick(r.vibrationPattern, PATTERNS, defaults.vibrationPattern),
    handedness: pick(r.handedness, HANDS, defaults.handedness),
  };
}

export const defaultSettings: DeviceSettings = defaults;

function read(): DeviceSettings {
  try {
    return normalizeSettings(JSON.parse(localStorage.getItem(KEY) ?? '{}'));
  } catch {
    return defaults;
  }
}

let current = read();
const listeners = new Set<() => void>();

export const settings = {
  get: () => current,
  update(patch: Partial<DeviceSettings>) {
    current = normalizeSettings({ ...current, ...patch });
    localStorage.setItem(KEY, JSON.stringify(current));
    for (const l of listeners) l();
  },
  subscribe(l: () => void) {
    listeners.add(l);
    return () => listeners.delete(l);
  },
};

export const useSettings = () => useSyncExternalStore(settings.subscribe, settings.get, settings.get);
