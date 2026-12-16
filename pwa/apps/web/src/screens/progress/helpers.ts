// Pure helpers of the progress, history and body-weight screens.
import {
  addDays,
  convertWeight,
  toLocalMidnight,
  type ExerciseProgressPointDto,
  type HistorySessionDto,
  type LocalDate,
  type MeasurementDto,
  type WeeklyProgressDto,
  type WeightUnit,
} from '@forge/domain';

export const MIN_WEIGHT_KG = 20;
export const MAX_WEIGHT_KG = 400;
export const HISTORY_PAGE = 20;

/** Days since epoch of a local date, for proportional chart axes. */
export const epochDay = (d: LocalDate): number => Math.round(toLocalMidnight(d).getTime() / 86_400_000);

/** "12 dic" */
export function dayMonth(locale: string, d: LocalDate): string {
  return new Intl.DateTimeFormat(locale, { day: 'numeric', month: 'short' }).format(toLocalMidnight(d));
}

/** 3725 → "1 h 02 min"; 540 → "9 min"; null/0 → null. */
export function formatDuration(seconds: number | null): string | null {
  if (seconds == null || !(seconds > 0)) return null;
  const m = Math.round(seconds / 60);
  if (m < 60) return `${Math.max(1, m)} min`;
  return `${Math.floor(m / 60)} h ${String(m % 60).padStart(2, '0')} min`;
}

/** Active time of a finished session from its timestamps, or null if it never ended. */
export function sessionSeconds(startedAt: string, endedAt: string | null, pausedTotalSeconds: number): number | null {
  if (!endedAt) return null;
  const s = (Date.parse(endedAt) - Date.parse(startedAt)) / 1000 - pausedTotalSeconds;
  return Number.isFinite(s) && s > 0 ? Math.round(s) : null;
}

// ── Body weight ─────────────────────────────────────────────────────────────

export type WeightParse = { ok: true; kg: number } | { ok: false; reason: 'empty' | 'invalid' | 'range' };

/** Reads what the athlete typed (comma or dot) in [unit] and converts it to kg for the API. */
export function parseWeightInput(text: string, unit: WeightUnit): WeightParse {
  const raw = text.trim().replace(',', '.');
  if (raw === '') return { ok: false, reason: 'empty' };
  if (!/^\d+(\.\d+)?$/.test(raw)) return { ok: false, reason: 'invalid' };
  const kg = Math.round(convertWeight(Number(raw), unit, 'kg') * 100) / 100;
  if (kg < MIN_WEIGHT_KG || kg > MAX_WEIGHT_KG) return { ok: false, reason: 'range' };
  return { ok: true, kg };
}

/** Allowed typed range in [unit], for the validation message. */
export const weightRange = (unit: WeightUnit): [number, number] => [
  Math.ceil(convertWeight(MIN_WEIGHT_KG, 'kg', unit)),
  Math.floor(convertWeight(MAX_WEIGHT_KG, 'kg', unit)),
];

/** Stored kg shown in the athlete's unit, one decimal. */
export const kgToUnit = (kg: number, unit: WeightUnit): number => Math.round(convertWeight(kg, 'kg', unit) * 10) / 10;

export interface WeightTrend {
  /** Change in kg between the first and last weighing inside the window. */
  deltaKg: number;
  days: number;
}

/** Change over the last [days] days; null with fewer than two weighings in the window. */
export function weightTrend(list: MeasurementDto[], today: LocalDate, days = 30): WeightTrend | null {
  const from = addDays(today, -days);
  const inWindow = list.filter((m) => m.weightKg != null && m.measuredOn >= from && m.measuredOn <= today).sort((a, b) => a.measuredOn.localeCompare(b.measuredOn));
  if (inWindow.length < 2) return null;
  const first = inWindow[0]!;
  const last = inWindow[inWindow.length - 1]!;
  return { deltaKg: Math.round((last.weightKg! - first.weightKg!) * 10) / 10, days };
}

// ── Exercise progress ───────────────────────────────────────────────────────

export type ExerciseMetric = 'e1rm' | 'topWeight' | 'volume';

export const metricValue = (p: ExerciseProgressPointDto, m: ExerciseMetric): number | null =>
  m === 'e1rm' ? p.e1rm : m === 'topWeight' ? p.topWeight : p.volume > 0 ? p.volume : null;

/** Points that have a value for the metric (never invents zeros). */
export function metricPoints(points: ExerciseProgressPointDto[], m: ExerciseMetric): { point: ExerciseProgressPointDto; y: number }[] {
  return points.flatMap((point) => {
    const y = metricValue(point, m);
    return y == null ? [] : [{ point, y }];
  });
}

/** Metrics that have data, in display order. */
export const availableMetrics = (points: ExerciseProgressPointDto[]): ExerciseMetric[] =>
  (['e1rm', 'topWeight', 'volume'] as const).filter((m) => metricPoints(points, m).length > 0);

// ── Weekly overview ─────────────────────────────────────────────────────────

export interface WeeklyTotals {
  done: number;
  scheduled: number;
  /** Percent of scheduled sessions done; null when nothing was scheduled. */
  adherence: number | null;
  cardioMinutes: number;
  volume: number;
}

export function weeklyTotals(weeks: WeeklyProgressDto[]): WeeklyTotals {
  const done = weeks.reduce((s, w) => s + w.done, 0);
  const scheduled = weeks.reduce((s, w) => s + w.scheduled, 0);
  return {
    done,
    scheduled,
    adherence: scheduled > 0 ? Math.round(Math.min(100, (done / scheduled) * 100)) : null,
    cardioMinutes: weeks.reduce((s, w) => s + w.cardioMinutes, 0),
    volume: weeks.reduce((s, w) => s + w.volume, 0),
  };
}

/** True when the weeks hold nothing recorded at all. */
export const weeksEmpty = (weeks: WeeklyProgressDto[]): boolean =>
  weeks.every((w) => w.volume === 0 && w.completedSets === 0 && w.cardioMinutes === 0 && w.done === 0 && w.strengthSessions === 0);

// ── History pagination ──────────────────────────────────────────────────────

/** Position after which the next history page starts (exclusive on date and id). */
export interface HistoryCursor {
  before: LocalDate;
  beforeId: string;
}

/** Cursor for the next page, from the last item; undefined when it was the last page. */
export function nextHistoryCursor(page: HistorySessionDto[], limit = HISTORY_PAGE): HistoryCursor | undefined {
  const last = page.at(-1);
  return page.length < limit || !last ? undefined : { before: last.performedOn, beforeId: last.id };
}

/** Concatenates pages dropping repeated sessions (defensive: a refetch can shift pages). */
export function mergeHistory(pages: HistorySessionDto[][]): HistorySessionDto[] {
  const seen = new Set<string>();
  const out: HistorySessionDto[] = [];
  for (const s of pages.flat()) {
    if (seen.has(s.id)) continue;
    seen.add(s.id);
    out.push(s);
  }
  return out;
}
