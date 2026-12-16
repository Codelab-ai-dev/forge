import { describe, expect, it } from 'vitest';
import { DISMISS_DAYS, detectPlatform, isDismissed, isIOSNonSafari, shouldShowInstallCard } from '../src/lib/install.ts';
import { pendingPath, resolveTodayTarget } from '../src/screens/Today.tsx';

const IPHONE = 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_4 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.4 Mobile/15E148 Safari/604.1';
const IPAD_AS_MAC = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.4 Safari/605.1.15';
const ANDROID = 'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Mobile Safari/537.36';
const MAC = IPAD_AS_MAC;
const WIN = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/124.0 Safari/537.36';
const CRIOS = 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_4 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) CriOS/124.0 Mobile/15E148 Safari/604.1';

describe('platform detection', () => {
  it('detects phones and desktops', () => {
    expect(detectPlatform({ userAgent: IPHONE })).toBe('ios');
    expect(detectPlatform({ userAgent: ANDROID })).toBe('android');
    expect(detectPlatform({ userAgent: WIN })).toBe('desktop');
    expect(detectPlatform({ userAgent: 'curl/8' })).toBe('other');
  });
  it('treats iPadOS reporting as Mac as iOS only with touch', () => {
    expect(detectPlatform({ userAgent: IPAD_AS_MAC, platform: 'MacIntel', maxTouchPoints: 5 })).toBe('ios');
    expect(detectPlatform({ userAgent: MAC, platform: 'MacIntel', maxTouchPoints: 0 })).toBe('desktop');
  });
  it('flags non-Safari iOS browsers', () => {
    expect(isIOSNonSafari({ userAgent: CRIOS })).toBe(true);
    expect(isIOSNonSafari({ userAgent: IPHONE })).toBe(false);
    expect(isIOSNonSafari({ userAgent: ANDROID })).toBe(false);
  });
});

describe('install card dismissal', () => {
  const now = Date.UTC(2026, 11, 15);
  const day = 86_400_000;
  it('hides for 30 days then shows again', () => {
    expect(isDismissed(null, now)).toBe(false);
    expect(isDismissed(now - 29 * day, now)).toBe(true);
    expect(isDismissed(now - DISMISS_DAYS * day, now)).toBe(false);
    expect(isDismissed(NaN, now)).toBe(false);
    expect(isDismissed(now + day, now)).toBe(false);
  });
  it('only shows on phones that have not installed', () => {
    const base = { installed: false, platform: 'ios' as const, dismissedAt: null, now };
    expect(shouldShowInstallCard(base)).toBe(true);
    expect(shouldShowInstallCard({ ...base, platform: 'android' })).toBe(true);
    expect(shouldShowInstallCard({ ...base, platform: 'desktop' })).toBe(false);
    expect(shouldShowInstallCard({ ...base, installed: true })).toBe(false);
    expect(shouldShowInstallCard({ ...base, dismissedAt: now - day })).toBe(false);
  });
});

describe('/today target', () => {
  const w = (id: string, status: 'scheduled' | 'inProgress' | 'completed', sessionType: 'strength' | 'conditioning' | 'mobility') =>
    ({ id, status, sessionType, scheduledDate: '2026-12-15' }) as const;
  it('prefers an open strength session', () => {
    const ws = [w('a', 'completed', 'mobility'), w('b', 'inProgress', 'strength')];
    expect(resolveTodayTarget(ws, new Map([['b', { id: 'sess1' }]]))).toBe('/train/live/sess1');
  });
  it('resumes an open cardio block', () => {
    expect(resolveTodayTarget([w('c', 'inProgress', 'conditioning')], new Map([['c', { id: 's2' }]]))).toBe('/train/session/c/cardio/0');
  });
  it('falls back to the first pending workout', () => {
    const ws = [w('a', 'completed', 'strength'), w('b', 'scheduled', 'strength'), w('c', 'scheduled', 'mobility')];
    expect(resolveTodayTarget(ws, new Map())).toBe('/train/session/b');
  });
  it('goes to /train on rest days or when all done', () => {
    expect(resolveTodayTarget([], new Map())).toBe('/train');
    expect(pendingPath([w('a', 'completed', 'strength')])).toBe('/train');
  });
});
