import { addDays, isoWeekday, startOfWeek, type LocalDate } from '@forge/domain';

const PENDING_KEY = 'forge.pendingInvite';
const CODE_RE = /^[A-Za-z0-9]{4,16}$/;

/** Codes are shown uppercase; typed or pasted ones may carry spaces or a full link. */
export function normalizeInviteCode(raw: string): string | null {
  let s = raw.trim();
  const m = s.match(/\/join\/([^/?#\s]+)/i);
  if (m) s = m[1];
  s = s.replace(/[\s-]/g, '').toUpperCase();
  return CODE_RE.test(s) ? s : null;
}

export const invitePath = (code: string) => `/join/${encodeURIComponent(code)}`;
export const inviteLink = (origin: string, code: string) => `${origin}${invitePath(code)}`;

/** Next Monday on or after [from]: the default start of an assigned program. */
export function nextMonday(from: LocalDate): LocalDate {
  return isoWeekday(from) === 1 ? from : addDays(startOfWeek(from), 7);
}

/** 0..1 share of scheduled sessions done; null without scheduled sessions. */
export function adherenceFraction(a: { scheduled: number; done: number }): number | null {
  if (a.scheduled <= 0) return null;
  return Math.min(1, Math.max(0, a.done / a.scheduled));
}

export const adherencePercent = (a: { scheduled: number; done: number }): number | null => {
  const f = adherenceFraction(a);
  return f == null ? null : Math.round(f * 100);
};

// ── Pending invite (survives the sign-in detour) ────────────────────────────

type StorageLike = Pick<Storage, 'getItem' | 'setItem' | 'removeItem'>;
const defaultStorage = (): StorageLike | null => {
  try {
    return typeof sessionStorage === 'undefined' ? null : sessionStorage;
  } catch {
    return null;
  }
};

export function savePendingInvite(code: string, storage: StorageLike | null = defaultStorage()) {
  const c = normalizeInviteCode(code);
  if (c) storage?.setItem(PENDING_KEY, c);
}

export function readPendingInvite(storage: StorageLike | null = defaultStorage()): string | null {
  const v = storage?.getItem(PENDING_KEY);
  return v ? normalizeInviteCode(v) : null;
}

export function clearPendingInvite(storage: StorageLike | null = defaultStorage()) {
  storage?.removeItem(PENDING_KEY);
}
