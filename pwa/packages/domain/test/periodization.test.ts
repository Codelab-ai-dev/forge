import { describe, expect, test } from 'vitest';
import { buildAthleticPrepProgram, resolvePrescription, type PrescriptionTemplate } from '../src/index.ts';

const program = buildAthleticPrepProgram();
const week = (n: number) => program.weeks.find((w) => w.weekNumber === n)!;

const squat: PrescriptionTemplate = { role: 'primary', baseSets: 3, baseRepsMin: 6, baseRepsMax: 8, restSeconds: 150 };
const rdl: PrescriptionTemplate = { role: 'secondary', baseSets: 3, baseRepsMin: 8, baseRepsMax: 8 };
const calves: PrescriptionTemplate = { role: 'accessory', baseSets: 3, baseRepsMin: 12, baseRepsMax: 15 };

describe('resolvePrescription', () => {
  test('week 1 primary lift uses 2 × 10–12 at RIR 4–5', () => {
    const r = resolvePrescription(squat, week(1))!;
    expect(r.sets).toBe(2);
    expect(r.optionalExtraSets).toBe(0);
    expect([r.repsMin, r.repsMax]).toEqual([10, 12]);
    expect([r.rirMin, r.rirMax]).toEqual([4, 5]);
    expect(r.restSeconds).toBe(150);
    expect(r.notes).toContain('weekRuleApplied');
  });

  test('week 1 never prescribes the template maximum volume', () => {
    for (const t of [squat, rdl, calves]) expect(resolvePrescription(t, week(1))!.sets).toBeLessThan(t.baseSets);
  });

  test('a 3–4 set week prescribes 3 and offers 1 optional set', () => {
    const r = resolvePrescription(squat, week(7))!;
    expect(r.sets).toBe(3);
    expect(r.optionalExtraSets).toBe(1);
    expect(r.notes).toContain('extraSetsIfTolerated');
    expect([r.rirMin, r.rirMax]).toEqual([2, 2]);
  });

  test('phase 3 moves primary lifts to 4–6 reps', () => {
    const r = resolvePrescription(squat, week(9))!;
    expect([r.repsMin, r.repsMax]).toEqual([4, 6]);
    expect(r.sets).toBe(3);
  });

  test('secondary keeps template reps and never exceeds template sets', () => {
    const r = resolvePrescription(rdl, week(10))!;
    expect([r.repsMin, r.repsMax]).toEqual([8, 8]);
    expect(r.sets).toBe(3);
    expect(r.optionalExtraSets).toBe(0);
    expect(r.notes).toContain('templateRepsKept');
  });

  test('accessories are capped by the week and keep their reps', () => {
    const r = resolvePrescription(calves, week(2))!;
    expect(r.sets).toBe(2);
    expect([r.repsMin, r.repsMax]).toEqual([12, 15]);
    expect(r.notes).toContain('setsCappedByWeek');
    expect(resolvePrescription(calves, week(5))!.sets).toBe(3);
  });

  test('deload weeks are flagged and reduce volume', () => {
    const w7 = resolvePrescription(squat, week(7))!;
    const w8 = resolvePrescription(squat, week(8))!;
    expect(w8.sets).toBeLessThan(w7.sets);
    expect(w8.rirMin!).toBeGreaterThan(w7.rirMin!);
    expect(w8.notes).toContain('deloadWeek');
  });

  test('week windows include and exclude prescriptions', () => {
    const nordic: PrescriptionTemplate = { role: 'accessory', baseSets: 1, baseRepsMin: 3, baseRepsMax: 5, fromWeek: 5, toWeek: 8 };
    expect(resolvePrescription(nordic, week(4))).toBeNull();
    expect(resolvePrescription(nordic, week(5))).not.toBeNull();
    expect(resolvePrescription(nordic, week(9))).toBeNull();
  });
});

describe('Athletic prep seed', () => {
  test('has 16 consecutive weeks covered by 4 phases', () => {
    expect(program.weeks.map((w) => w.weekNumber)).toEqual(Array.from({ length: 16 }, (_, i) => i + 1));
    for (const w of program.weeks) {
      const phases = program.phases.filter((p) => w.weekNumber >= p.startWeek && w.weekNumber <= p.endWeek);
      expect(phases).toHaveLength(1);
      expect(phases[0].number).toBe(w.phaseNumber);
    }
  });

  test('ranges are always valid', () => {
    for (const w of program.weeks) {
      expect(w.rirMin).toBeLessThanOrEqual(w.rirMax);
      expect(w.mainSetsMin).toBeLessThanOrEqual(w.mainSetsMax);
      expect(w.mainRepsMin).toBeLessThanOrEqual(w.mainRepsMax);
    }
  });
});
