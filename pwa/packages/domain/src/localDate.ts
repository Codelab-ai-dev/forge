/**
 * A calendar date without time or time zone, as `yyyy-MM-dd`.
 *
 * Training days are calendar concepts: a session scheduled for Monday stays
 * on Monday whatever the device's time zone. The string form sorts
 * lexicographically, travels unchanged through JSON and maps to Postgres
 * `date`.
 */
export type LocalDate = string;

const PATTERN = /^(\d{4})-(\d{2})-(\d{2})$/;
const DAY_MS = 86_400_000;

function toUtcMs(date: LocalDate): number {
  const m = PATTERN.exec(date);
  if (!m) throw new RangeError(`Invalid LocalDate: ${date}`);
  const [y, mo, d] = [Number(m[1]), Number(m[2]), Number(m[3])];
  const ms = Date.UTC(y, mo - 1, d);
  const check = new Date(ms);
  if (check.getUTCFullYear() !== y || check.getUTCMonth() !== mo - 1 || check.getUTCDate() !== d) {
    throw new RangeError(`Invalid LocalDate: ${date}`);
  }
  return ms;
}

function fromUtcMs(ms: number): LocalDate {
  const d = new Date(ms);
  return localDate(d.getUTCFullYear(), d.getUTCMonth() + 1, d.getUTCDate());
}

/** Builds a date, throwing on impossible values such as February 30. */
export function localDate(year: number, month: number, day: number): LocalDate {
  const s = `${String(year).padStart(4, '0')}-${String(month).padStart(2, '0')}-${String(day).padStart(2, '0')}`;
  toUtcMs(s);
  return s;
}

/** Validates `yyyy-MM-dd`; throws RangeError otherwise. */
export function parseLocalDate(value: string): LocalDate {
  toUtcMs(value);
  return value;
}

export function isLocalDate(value: unknown): value is LocalDate {
  if (typeof value !== 'string') return false;
  try {
    toUtcMs(value);
    return true;
  } catch {
    return false;
  }
}

/** Calendar date of [instant] in the runtime's local time zone. */
export function localDateOf(instant: Date): LocalDate {
  return localDate(instant.getFullYear(), instant.getMonth() + 1, instant.getDate());
}

export function today(): LocalDate {
  return localDateOf(new Date());
}

export function addDays(date: LocalDate, days: number): LocalDate {
  return fromUtcMs(toUtcMs(date) + days * DAY_MS);
}

/** Whole days from [from] to [to]; positive when [to] is later. */
export function daysUntil(from: LocalDate, to: LocalDate): number {
  return Math.round((toUtcMs(to) - toUtcMs(from)) / DAY_MS);
}

/** ISO weekday: Monday = 1 … Sunday = 7. */
export function isoWeekday(date: LocalDate): number {
  const d = new Date(toUtcMs(date)).getUTCDay();
  return d === 0 ? 7 : d;
}

/** Monday of the ISO week containing [date]. */
export function startOfWeek(date: LocalDate): LocalDate {
  return addDays(date, 1 - isoWeekday(date));
}

export const compareDates = (a: LocalDate, b: LocalDate): number => (a < b ? -1 : a > b ? 1 : 0);
export const isBefore = (a: LocalDate, b: LocalDate): boolean => a < b;
export const isAfter = (a: LocalDate, b: LocalDate): boolean => a > b;

/** Local midnight, for display with Intl formatters. */
export function toLocalMidnight(date: LocalDate): Date {
  const [y, m, d] = date.split('-').map(Number);
  return new Date(y, m - 1, d);
}
