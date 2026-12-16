import { describe, expect, it } from 'vitest';
import es from '../src/i18n/es.json';
import en from '../src/i18n/en.json';
import { base64UrlToBytes, bytesToBase64Url, derivePushState, isIOSUserAgent, type PushInputs } from '../src/lib/push.ts';
import { defaultSettings, normalizeSettings } from '../src/lib/settings.ts';
import { cueGain, cuePattern, TONE_PRESETS, VIBRATION_PATTERNS } from '../src/lib/timers.ts';

describe('base64url', () => {
  it('round-trips a VAPID-sized key', () => {
    const bytes = new Uint8Array(65).map((_, i) => (i * 37 + 250) % 256);
    bytes[0] = 4;
    const enc = bytesToBase64Url(bytes);
    expect(enc).not.toMatch(/[+/=]/);
    expect([...base64UrlToBytes(enc)]).toEqual([...bytes]);
  });
  it('decodes url-safe characters without padding', () => {
    expect([...base64UrlToBytes('-_8')]).toEqual([0xfb, 0xff]);
    expect(bytesToBase64Url(new Uint8Array([0xfb, 0xff]))).toBe('-_8');
  });
});

const base: PushInputs = {
  supported: true,
  ios: false,
  standalone: false,
  permission: 'default',
  serverEnabled: true,
  subscribed: false,
  failure: null,
  loading: false,
};
describe('derivePushState', () => {
  it('covers each state', () => {
    expect(derivePushState(base)).toBe('off');
    expect(derivePushState({ ...base, subscribed: true, permission: 'granted' })).toBe('on');
    expect(derivePushState({ ...base, subscribed: true, permission: 'default' })).toBe('off');
    expect(derivePushState({ ...base, supported: false })).toBe('unsupported');
    expect(derivePushState({ ...base, permission: 'denied' })).toBe('denied');
    expect(derivePushState({ ...base, serverEnabled: false })).toBe('server-disabled');
    expect(derivePushState({ ...base, failure: 'offline' })).toBe('offline');
    expect(derivePushState({ ...base, failure: 'error' })).toBe('error');
    expect(derivePushState({ ...base, loading: true })).toBe('loading');
  });
  it('iOS outside the Home Screen app asks to install, even without PushManager', () => {
    expect(derivePushState({ ...base, ios: true, supported: false })).toBe('ios-install');
    expect(derivePushState({ ...base, ios: true, standalone: true })).toBe('off');
  });
  it('detects iOS user agents', () => {
    expect(isIOSUserAgent('Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X)')).toBe(true);
    expect(isIOSUserAgent('Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)', 5)).toBe(true);
    expect(isIOSUserAgent('Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)', 0)).toBe(false);
    expect(isIOSUserAgent('Mozilla/5.0 (Linux; Android 14)')).toBe(false);
  });
});

describe('settings', () => {
  it('fills new fields for old stored settings', () => {
    const s = normalizeSettings({ restNotifications: true, keepAwake: false });
    expect(s).toEqual({ ...defaultSettings, restNotifications: true, keepAwake: false });
  });
  it('drops invalid values and clamps volume', () => {
    const s = normalizeSettings({ soundTone: 'x', vibrationPattern: 3, handedness: 'up', soundVolume: 7, sound: 'yes' });
    expect(s.soundTone).toBe('double');
    expect(s.vibrationPattern).toBe('short');
    expect(s.handedness).toBe('right');
    expect(s.soundVolume).toBe(1);
    expect(s.sound).toBe(true);
    expect(normalizeSettings(null)).toEqual(defaultSettings);
    expect(normalizeSettings({ soundVolume: -1 }).soundVolume).toBe(0);
  });
});

describe('cues', () => {
  it('selects the vibration pattern or nothing', () => {
    expect(cuePattern({ vibration: true, vibrationPattern: 'short' })).toEqual(VIBRATION_PATTERNS.short);
    expect(cuePattern({ vibration: true, vibrationPattern: 'long' })).toEqual(VIBRATION_PATTERNS.long);
    expect(cuePattern({ vibration: false, vibrationPattern: 'long' })).toBeNull();
    expect(VIBRATION_PATTERNS.long.reduce((a, b) => a + b)).toBeGreaterThan(VIBRATION_PATTERNS.short.reduce((a, b) => a + b));
  });
  it('scales gain with volume', () => {
    expect(cueGain(0)).toBe(0);
    expect(cueGain(2)).toBeCloseTo(cueGain(1));
    expect(cueGain(0.5)).toBeLessThan(cueGain(1));
    expect(Object.keys(TONE_PRESETS).sort()).toEqual(['bell', 'double', 'low']);
  });
  it('has Spanish and English texts for every alerts key', () => {
    const keys = Object.keys(es).filter((k) => k.startsWith('alerts'));
    expect(keys.length).toBeGreaterThan(20);
    for (const k of keys) expect((en as Record<string, string>)[k]).toBeTruthy();
  });
});
