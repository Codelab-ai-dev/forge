import { describe, expect, test } from 'vitest';
import { suggestLoad, loadIncrement, type PreviousPerformanceDto, type PreviousSetDto, type SuggestLoadInput } from '../src/index.ts';

const set = (reps: number | null, weight: number | null = 60, rir: number | null = null, unit: 'kg' | 'lb' = 'kg'): PreviousSetDto => ({
  weight,
  unit,
  reps,
  rir,
});

function prev(sets: PreviousSetDto[], patch: Partial<PreviousPerformanceDto> = {}): PreviousPerformanceDto {
  return {
    sessionId: 's0',
    performedOn: '2026-12-07',
    targetSets: 3,
    targetRepsMin: 6,
    targetRepsMax: 8,
    targetRirMin: 2,
    targetRirMax: 3,
    sets,
    ...patch,
  };
}

const input = (previous: PreviousPerformanceDto | null, patch: Partial<SuggestLoadInput> = {}): SuggestLoadInput => ({
  loadType: 'barbellTotal',
  repsMin: 6,
  repsMax: 8,
  rirMin: 2,
  rirMax: 3,
  isDeloadWeek: false,
  previous,
  unit: 'kg',
  ...patch,
});

describe('suggestLoad', () => {
  test('null without history or weights', () => {
    expect(suggestLoad(input(null))).toBeNull();
    expect(suggestLoad(input(prev([])))).toBeNull();
    expect(suggestLoad(input(prev([set(8, null), set(8, null)])))).toBeNull();
  });

  test.each(['bodyweight', 'bodyweightAssisted', 'band'] as const)('null for %s', (loadType) => {
    expect(suggestLoad(input(prev([set(8), set(8), set(8)]), { loadType }))).toBeNull();
  });

  test('increases when every set reached the top of the range', () => {
    const r = suggestLoad(input(prev([set(8, 60, 3), set(8, 60, 2), set(8, 60, 2)])));
    expect(r).toEqual({ kind: 'increase', weight: 62.5, unit: 'kg', reasons: ['allRepsAtTarget', 'rirAboveTarget'] });
  });

  test('increase notes a missing RIR and ignores sets without RIR', () => {
    expect(suggestLoad(input(prev([set(8), set(8), set(8)])))?.reasons).toEqual(['allRepsAtTarget', 'noRirRecorded']);
    const mixed = suggestLoad(input(prev([set(8, 60, 3), set(8), set(9)])));
    expect(mixed?.kind).toBe('increase');
    expect(mixed?.reasons).toEqual(['allRepsAtTarget', 'rirAboveTarget']);
  });

  test('holds when RIR was below target', () => {
    expect(suggestLoad(input(prev([set(8, 60, 1), set(8), set(8)])))).toEqual({ kind: 'hold', weight: 60, unit: 'kg', reasons: [] });
  });

  test('holds when fewer sets than targeted were completed', () => {
    expect(suggestLoad(input(prev([set(8), set(8)])))?.kind).toBe('hold');
  });

  test('uses all completed sets when targetSets is null', () => {
    expect(suggestLoad(input(prev([set(8), set(8)], { targetSets: null })))?.kind).toBe('increase');
  });

  test('holds when a set missed the top of the range but stayed in it', () => {
    expect(suggestLoad(input(prev([set(8), set(7), set(8)])))?.kind).toBe('hold');
  });

  test('without repsMax any complete session can increase', () => {
    expect(suggestLoad(input(prev([set(5), set(5), set(5)], { targetRepsMax: null, targetRepsMin: null })))?.kind).toBe('increase');
  });

  test('a set with unknown reps blocks the increase', () => {
    expect(suggestLoad(input(prev([set(null), set(8), set(8)])))?.kind).toBe('hold');
  });

  test('decreases with two sets below the minimum', () => {
    const r = suggestLoad(input(prev([set(8), set(5), set(4)])));
    expect(r).toEqual({ kind: 'decrease', weight: 57.5, unit: 'kg', reasons: ['missedReps'] });
  });

  test('one set below the minimum holds, unless its RIR was 0', () => {
    expect(suggestLoad(input(prev([set(8), set(8), set(5, 60, 1)])))?.kind).toBe('hold');
    expect(suggestLoad(input(prev([set(8), set(8), set(5, 60, 0)])))?.kind).toBe('decrease');
  });

  test('RIR 0 on a set within range is not a decrease', () => {
    expect(suggestLoad(input(prev([set(8, 60, 0), set(8), set(8)])))?.kind).toBe('hold');
  });

  test('decrease never goes below zero', () => {
    expect(suggestLoad(input(prev([set(1, 1), set(1, 1), set(1, 1)]), { loadType: 'machine' }))?.weight).toBe(0);
  });

  test('deload week drops to about 90 percent, rounded to a loadable step', () => {
    const r = suggestLoad(input(prev([set(8, 100), set(8, 100), set(8, 100)]), { isDeloadWeek: true }));
    expect(r).toEqual({ kind: 'decrease', weight: 90, unit: 'kg', reasons: ['deloadWeek'] });
    expect(suggestLoad(input(prev([set(8, 62.5)]), { isDeloadWeek: true }))?.weight).toBe(56.5);
    expect(suggestLoad(input(prev([set(8, 135, null, 'lb')]), { isDeloadWeek: true, unit: 'lb' }))?.weight).toBe(122.5);
  });

  test('deload wins over a good previous session', () => {
    expect(suggestLoad(input(prev([set(8), set(8), set(8)]), { isDeloadWeek: true }))?.kind).toBe('decrease');
  });

  test('base is the heaviest set', () => {
    const r = suggestLoad(input(prev([set(8, 50), set(8, 60), set(8, 55)])));
    expect(r?.weight).toBe(62.5);
  });

  test('converts units to the requested one', () => {
    const lb = prev([set(8, 135, null, 'lb'), set(8, 135, null, 'lb'), set(8, 135, null, 'lb')]);
    const kg = suggestLoad(input(lb, { unit: 'kg' }));
    // 135 lb = 61.23 kg -> 61 kg loadable, +2.5
    expect(kg).toMatchObject({ kind: 'increase', weight: 63.5, unit: 'kg' });
    expect(suggestLoad(input(lb, { unit: 'lb' }))).toMatchObject({ weight: 140, unit: 'lb' });
    const fromKg = prev([set(8, 60), set(8, 60), set(8, 60)]);
    // 60 kg = 132.28 lb -> 132.5 lb, +5
    expect(suggestLoad(input(fromKg, { unit: 'lb' }))).toMatchObject({ weight: 137.5, unit: 'lb' });
  });

  test.each([
    ['barbellTotal', 'kg', 2.5],
    ['barbellTotal', 'lb', 5],
    ['dumbbellEach', 'kg', 2],
    ['dumbbellEach', 'lb', 5],
    ['machine', 'kg', 5],
    ['machine', 'lb', 10],
    ['bodyweightPlusLoad', 'kg', 2.5],
    ['bodyweightPlusLoad', 'lb', 5],
  ] as const)('increment for %s in %s is %d', (loadType, unit, inc) => {
    expect(loadIncrement(loadType, unit)).toBe(inc);
    const p = prev([set(8, 40, null, unit), set(8, 40, null, unit), set(8, 40, null, unit)]);
    expect(suggestLoad(input(p, { loadType, unit }))?.weight).toBe(40 + inc);
  });
});
