import { COACH_ATHLETE_HEADER } from '@forge/domain';
import { describe, expect, it } from 'vitest';
import { actingHeaders, CoachReadOnlyError, isActingScoped, NetworkError } from '../src/api/http.ts';
import coachEn from '../src/i18n/web.coach.en.json';
import coachEs from '../src/i18n/web.coach.es.json';
import es from '../src/i18n/es.json';
import { joinAppPath } from '../src/screens/coach/CoachContext.tsx';
import {
  adherenceFraction,
  adherencePercent,
  clearPendingInvite,
  inviteLink,
  invitePath,
  nextMonday,
  normalizeInviteCode,
  readPendingInvite,
  savePendingInvite,
} from '../src/screens/coach/helpers.ts';

const memory = () => {
  const m = new Map<string, string>();
  return { getItem: (k: string) => m.get(k) ?? null, setItem: (k: string, v: string) => void m.set(k, v), removeItem: (k: string) => void m.delete(k) };
};

describe('acting as an athlete', () => {
  it('adds the header to scoped GETs only while acting', () => {
    expect(actingHeaders('GET', '/api/programs/active', 'a1')).toEqual({ [COACH_ATHLETE_HEADER]: 'a1' });
    expect(actingHeaders('GET', '/api/programs/active', null)).toEqual({});
  });
  it('refuses scoped writes with an error the offline queue treats as retryable', () => {
    expect(() => actingHeaders('POST', '/api/mutations', 'a1')).toThrow(CoachReadOnlyError);
    expect(new CoachReadOnlyError()).toBeInstanceOf(NetworkError);
    expect(() => actingHeaders('PUT', '/api/recovery/checkins/2026-01-01', 'a1')).toThrow();
  });
  it('leaves the coach account endpoints alone', () => {
    for (const p of ['/api/auth/me', '/api/coach/athletes', '/api/coach/athletes/a1/assign', '/api/invites/ABC', '/api/athlete/coaches']) {
      expect(isActingScoped(p)).toBe(false);
      expect(actingHeaders('POST', p, 'a1')).toEqual({});
    }
  });
});

describe('coach helpers', () => {
  it('computes adherence', () => {
    expect(adherencePercent({ scheduled: 8, done: 6 })).toBe(75);
    expect(adherencePercent({ scheduled: 0, done: 0 })).toBeNull();
    expect(adherenceFraction({ scheduled: 4, done: 9 })).toBe(1);
  });
  it('builds invite links', () => {
    expect(invitePath('ABCD2345')).toBe('/join/ABCD2345');
    expect(inviteLink('https://forge.app', 'ABCD2345')).toBe('https://forge.app/join/ABCD2345');
  });
  it('normalizes codes typed, pasted or linked', () => {
    expect(normalizeInviteCode(' abcd-2345 ')).toBe('ABCD2345');
    expect(normalizeInviteCode('https://forge.app/join/abcd2345?x=1')).toBe('ABCD2345');
    expect(normalizeInviteCode('')).toBeNull();
    expect(normalizeInviteCode('no valido!')).toBeNull();
  });
  it('picks the next Monday', () => {
    expect(nextMonday('2026-12-15')).toBe('2026-12-21'); // Tuesday
    expect(nextMonday('2026-12-21')).toBe('2026-12-21'); // already Monday
    expect(nextMonday('2026-12-20')).toBe('2026-12-21'); // Sunday
  });
  it('keeps a pending invite until cleared', () => {
    const s = memory();
    expect(readPendingInvite(s)).toBeNull();
    savePendingInvite('abcd2345', s);
    expect(readPendingInvite(s)).toBe('ABCD2345');
    savePendingInvite('???', s);
    expect(readPendingInvite(s)).toBe('ABCD2345');
    clearPendingInvite(s);
    expect(readPendingInvite(s)).toBeNull();
  });
  it('prefixes app paths in coach mode only', () => {
    expect(joinAppPath('/coach/athletes/a1', '/progress?tab=history')).toBe('/coach/athletes/a1/progress?tab=history');
    expect(joinAppPath('/coach/athletes/a1', '/')).toBe('/coach/athletes/a1');
    expect(joinAppPath(null, '/train')).toBe('/train');
  });
});

describe('coach messages', () => {
  it('has the same keys in both languages and in the catalog', () => {
    expect(Object.keys(coachEn).sort()).toEqual(Object.keys(coachEs).sort());
    for (const k of Object.keys(coachEs)) expect(k.startsWith('coach')).toBe(true);
    for (const k of Object.keys(coachEs)) expect(k in es).toBe(true);
  });
});
