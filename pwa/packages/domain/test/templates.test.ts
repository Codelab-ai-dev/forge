import { describe, expect, test } from 'vitest';
import {
  FULL_BODY_3D_KEY,
  UPPER_LOWER_4D_KEY,
  exerciseSeeds,
  mobilitySeeds,
  programBlueprints,
} from '../src/index.ts';

const exerciseKeys = new Set(exerciseSeeds.map((e) => e.key));
const mobilityKeys = new Set(mobilitySeeds.map((e) => e.key));

describe.each([
  [FULL_BODY_3D_KEY, [1, 3, 5]],
  [UPPER_LOWER_4D_KEY, [1, 2, 4, 5]],
])('built-in program %s', (key, weekdays) => {
  const bp = programBlueprints[key]!();

  test('is registered under its key with 12 weeks numbered 1..N once', () => {
    expect(bp.key).toBe(key);
    expect(bp.durationWeeks).toBe(12);
    expect(bp.weeks.map((w) => w.weekNumber)).toEqual(Array.from({ length: 12 }, (_, i) => i + 1));
  });

  test('phases are contiguous from week 1 to the end and weeks refer to them', () => {
    let next = 1;
    for (const p of [...bp.phases].sort((a, b) => a.startWeek - b.startWeek)) {
      expect(p.startWeek).toBe(next);
      expect(p.endWeek).toBeGreaterThanOrEqual(p.startWeek);
      next = p.endWeek + 1;
    }
    expect(next).toBe(bp.durationWeeks + 1);
    const numbers = new Set(bp.phases.map((p) => p.number));
    for (const w of bp.weeks) {
      expect(numbers.has(w.phaseNumber)).toBe(true);
      const phase = bp.phases.find((p) => p.number === w.phaseNumber)!;
      expect(w.weekNumber).toBeGreaterThanOrEqual(phase.startWeek);
      expect(w.weekNumber).toBeLessThanOrEqual(phase.endWeek);
      expect(w.mainSetsMax).toBeGreaterThanOrEqual(w.mainSetsMin);
      expect(w.mainRepsMax).toBeGreaterThanOrEqual(w.mainRepsMin);
      expect(w.rirMax).toBeGreaterThanOrEqual(w.rirMin);
    }
  });

  test('has deload weeks at the end of each block', () => {
    expect(bp.weeks.filter((w) => w.isDeload).map((w) => w.weekNumber)).toEqual([4, 8, 12]);
  });

  test('strength days fall on the expected weekdays and use known exercises', () => {
    expect(bp.templates.map((t) => t.weekday)).toEqual(weekdays);
    expect(new Set(bp.templates.map((t) => t.key)).size).toBe(bp.templates.length);
    for (const t of bp.templates) {
      expect(t.type).toBe('strength');
      expect(t.exercises?.length).toBeGreaterThan(0);
      for (const e of t.exercises!) {
        expect((e.exerciseKey == null) !== (e.mobilityKey == null)).toBe(true);
        if (e.exerciseKey) expect(exerciseKeys.has(e.exerciseKey), e.exerciseKey).toBe(true);
        if (e.mobilityKey) expect(mobilityKeys.has(e.mobilityKey), e.mobilityKey).toBe(true);
        const { fromWeek, toWeek } = e.prescription;
        if (fromWeek != null && toWeek != null) expect(fromWeek).toBeLessThanOrEqual(toWeek);
      }
    }
  });
});

test('plyometric exercises have an impact level and every alternative exists', () => {
  const plyo = exerciseSeeds.filter((e) => e.category === 'plyometric');
  expect(plyo.length).toBeGreaterThanOrEqual(18);
  expect(plyo.every((e) => e.impact != null)).toBe(true);
  expect(exerciseKeys.size).toBe(exerciseSeeds.length);
  for (const e of exerciseSeeds) for (const a of e.alternatives ?? []) expect(exerciseKeys.has(a)).toBe(true);
});
