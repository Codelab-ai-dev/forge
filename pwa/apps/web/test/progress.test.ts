import type { HistorySessionDto, MeasurementDto, WeeklyProgressDto } from '@forge/domain';
import { describe, expect, it } from 'vitest';
import {
  availableMetrics,
  formatDuration,
  kgToUnit,
  mergeHistory,
  metricPoints,
  nextHistoryCursor,
  parseWeightInput,
  sessionSeconds,
  weeklyTotals,
  weeksEmpty,
  weightTrend,
} from '../src/screens/progress/helpers.ts';
import { compact, labelIndexes, linePositions, linear, niceScale } from '../src/ui/charts.tsx';

const hist = (id: string, performedOn: string): HistorySessionDto => ({
  id, nameSnapshot: id, sessionType: 'strength', performedOn, status: 'completed', durationSeconds: 60, completedSets: 1, volume: 1, unit: 'kg', notes: null,
});
const week = (p: Partial<WeeklyProgressDto>): WeeklyProgressDto => ({
  weekStart: '2026-12-07', volume: 0, unit: 'kg', completedSets: 0, strengthSessions: 0, cardioMinutes: 0, scheduled: 0, done: 0, ...p,
});

describe('weight input', () => {
  it('accepts comma and dot in kg', () => {
    expect(parseWeightInput('72,5', 'kg')).toEqual({ ok: true, kg: 72.5 });
    expect(parseWeightInput(' 72.5 ', 'kg')).toEqual({ ok: true, kg: 72.5 });
  });
  it('converts pounds to kg before sending', () => {
    expect(parseWeightInput('180', 'lb')).toEqual({ ok: true, kg: 81.65 });
  });
  it('rejects empty, garbage and out of range', () => {
    expect(parseWeightInput('', 'kg')).toEqual({ ok: false, reason: 'empty' });
    expect(parseWeightInput('abc', 'kg')).toEqual({ ok: false, reason: 'invalid' });
    expect(parseWeightInput('-5', 'kg')).toEqual({ ok: false, reason: 'invalid' });
    expect(parseWeightInput('19', 'kg')).toEqual({ ok: false, reason: 'range' });
    expect(parseWeightInput('401', 'kg')).toEqual({ ok: false, reason: 'range' });
    expect(parseWeightInput('40', 'lb')).toEqual({ ok: false, reason: 'range' });
  });
  it('shows kg in the athlete unit', () => {
    expect(kgToUnit(81.65, 'lb')).toBe(180);
    expect(kgToUnit(72.54, 'kg')).toBe(72.5);
  });
});

describe('weight trend', () => {
  const m = (measuredOn: string, weightKg: number): MeasurementDto => ({ id: measuredOn, measuredOn, weightKg });
  it('needs two weighings in the window', () => {
    expect(weightTrend([], '2026-12-15')).toBeNull();
    expect(weightTrend([m('2026-12-10', 80)], '2026-12-15')).toBeNull();
    expect(weightTrend([m('2026-10-01', 80), m('2026-12-10', 79)], '2026-12-15')).toBeNull();
  });
  it('is last minus first inside the window', () => {
    expect(weightTrend([m('2026-12-14', 79.4), m('2026-11-20', 80)], '2026-12-15')?.deltaKg).toBe(-0.6);
  });
});

describe('formatting', () => {
  it('durations', () => {
    expect(formatDuration(null)).toBeNull();
    expect(formatDuration(0)).toBeNull();
    expect(formatDuration(30)).toBe('1 min');
    expect(formatDuration(540)).toBe('9 min');
    expect(formatDuration(3725)).toBe('1 h 02 min');
  });
  it('session seconds exclude pauses', () => {
    expect(sessionSeconds('2026-12-14T10:00:00Z', '2026-12-14T11:00:00Z', 600)).toBe(3000);
    expect(sessionSeconds('2026-12-14T10:00:00Z', null, 0)).toBeNull();
  });
});

describe('history pagination', () => {
  it('stops on a short page and uses the last performedOn', () => {
    const full = Array.from({ length: 20 }, (_, i) => hist(`s${i}`, `2026-12-${String(20 - i).padStart(2, '0')}`));
    expect(nextHistoryCursor(full)).toEqual({ before: '2026-12-01', beforeId: full.at(-1)!.id });
    expect(nextHistoryCursor(full.slice(0, 5))).toBeUndefined();
    expect(nextHistoryCursor([])).toBeUndefined();
  });
  it('merges pages without duplicates', () => {
    expect(mergeHistory([[hist('a', '2026-12-02'), hist('b', '2026-12-01')], [hist('b', '2026-12-01'), hist('c', '2026-11-30')]]).map((s) => s.id)).toEqual(['a', 'b', 'c']);
  });
});

describe('weekly totals', () => {
  it('computes adherence only when something was scheduled', () => {
    expect(weeklyTotals([week({})]).adherence).toBeNull();
    const t = weeklyTotals([week({ scheduled: 4, done: 3, cardioMinutes: 20 }), week({ scheduled: 4, done: 4, cardioMinutes: 10 })]);
    expect(t).toMatchObject({ done: 7, scheduled: 8, adherence: 88, cardioMinutes: 30 });
  });
  it('detects an empty history', () => {
    expect(weeksEmpty([week({}), week({})])).toBe(true);
    expect(weeksEmpty([week({}), week({ cardioMinutes: 5 })])).toBe(false);
  });
});

describe('exercise metrics', () => {
  const p = (e1rm: number | null, topWeight: number | null, volume: number) => ({ sessionId: 's', performedOn: '2026-12-01', topWeight, topReps: 5, e1rm, volume, sets: 3 });
  it('skips points without a value instead of plotting zeros', () => {
    const pts = [p(null, 50, 0), p(60, 55, 500)];
    expect(metricPoints(pts, 'e1rm').map((x) => x.y)).toEqual([60]);
    expect(metricPoints(pts, 'volume').map((x) => x.y)).toEqual([500]);
    expect(availableMetrics(pts)).toEqual(['e1rm', 'topWeight', 'volume']);
    expect(availableMetrics([p(null, null, 0)])).toEqual([]);
  });
});

describe('chart scaling', () => {
  it('builds round ticks that cover the data', () => {
    const s = niceScale(71.2, 84.9);
    expect(s.min).toBeLessThanOrEqual(71.2);
    expect(s.max).toBeGreaterThanOrEqual(84.9);
    expect(s.ticks.length).toBeGreaterThanOrEqual(3);
    expect(niceScale(0, 4300).ticks).toEqual([0, 2000, 4000, 6000]);
  });
  it('never degenerates for one value or zeros', () => {
    const s = niceScale(80, 80);
    expect(s.max).toBeGreaterThan(s.min);
    const z = niceScale(0, 0);
    expect(z.max).toBeGreaterThan(z.min);
  });
  it('maps linearly and handles flat domains', () => {
    expect(linear(5, 0, 10, 0, 100)).toBe(50);
    expect(linear(1, 1, 1, 0, 100)).toBe(50);
  });
  it('positions 0, 1 and many points', () => {
    const s = niceScale(0, 10);
    expect(linePositions([], s)).toEqual([]);
    const one = linePositions([{ x: 1, y: 5, xLabel: '', readout: '' }], s);
    expect(one).toHaveLength(1);
    const many = linePositions([{ x: 0, y: 0, xLabel: '', readout: '' }, { x: 10, y: 10, xLabel: '', readout: '' }], s);
    expect(many[0]!.cx).toBeLessThan(many[1]!.cx);
    expect(many[0]!.cy).toBeGreaterThan(many[1]!.cy);
  });
  it('picks x labels and compacts numbers', () => {
    expect(labelIndexes(0, 3)).toEqual([]);
    expect(labelIndexes(2, 3)).toEqual([0, 1]);
    expect(labelIndexes(12, 4)).toEqual([0, 4, 7, 11]);
    expect(compact(1200, 'en')).toBe('1.2K');
  });
});
