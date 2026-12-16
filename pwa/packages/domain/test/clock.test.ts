import { describe, expect, test } from 'vitest';
import {
  buildAthleticPrepProgram,
  convertToLoadable,
  convertWeight,
  elapsedSeconds,
  formatClock,
  IntervalPlan,
  planSession,
  restRemainingSeconds,
  targetRir,
} from '../src/index.ts';

const t0 = new Date(Date.UTC(2026, 9, 22, 18));
const plus = (ms: number) => new Date(t0.getTime() + ms);

describe('elapsedSeconds', () => {
  test('excludes paused time and freezes while paused', () => {
    const now = plus(600_000);
    expect(elapsedSeconds({ startedAt: t0, now })).toBe(600);
    expect(elapsedSeconds({ startedAt: t0, now, pausedTotalSeconds: 120 })).toBe(480);
    expect(elapsedSeconds({ startedAt: t0, now, pausedAt: plus(240_000) })).toBe(240);
  });

  test('never goes negative; accepts ISO strings', () => {
    expect(elapsedSeconds({ startedAt: t0, now: t0, pausedTotalSeconds: 5 })).toBe(0);
    expect(elapsedSeconds({ startedAt: t0.toISOString(), now: plus(5_000).toISOString() })).toBe(5);
  });
});

describe('restRemainingSeconds', () => {
  test('rounds up and stops at zero', () => {
    const ends = plus(90_000);
    expect(restRemainingSeconds({ now: t0, endsAt: ends })).toBe(90);
    expect(restRemainingSeconds({ now: plus(89_500), endsAt: ends })).toBe(1);
    expect(restRemainingSeconds({ now: plus(300_000), endsAt: ends })).toBe(0);
  });

  test('paused rest reports the frozen value; none when idle', () => {
    expect(restRemainingSeconds({ now: t0, pausedRemaining: 42 })).toBe(42);
    expect(restRemainingSeconds({ now: t0 })).toBeNull();
  });
});

test('formatClock', () => {
  expect(formatClock(5)).toBe('0:05');
  expect(formatClock(150)).toBe('2:30');
  expect(formatClock(3723)).toBe('1:02:03');
});

describe('IntervalPlan', () => {
  const plan = IntervalPlan.tryBuild({ warmupMinutes: 5, repeats: 6, workSeconds: 60, recoverySeconds: 120, cooldownMinutes: 5 })!;

  test('matches the prescribed total of 28 minutes', () => {
    expect(plan.totalSeconds).toBe(28 * 60);
    expect(plan.steps).toHaveLength(14);
    expect(plan.rounds).toBe(6);
  });

  test('locates the running step and its remaining time', () => {
    expect(plan.at(0)!.step.kind).toBe('warmup');
    const firstWork = plan.at(300)!;
    expect(firstWork.step).toMatchObject({ kind: 'work', round: 1 });
    expect(firstWork.remainingSeconds).toBe(60);
    const recovery = plan.at(300 + 60 + 30)!;
    expect(recovery.step.kind).toBe('recovery');
    expect(recovery.remainingSeconds).toBe(90);
    expect(plan.at(28 * 60 - 1)!.step.kind).toBe('cooldown');
    expect(plan.at(28 * 60)).toBeNull();
  });

  test('needs repeats and a work duration', () => {
    expect(IntervalPlan.tryBuild({ warmupMinutes: 5 })).toBeNull();
    expect(IntervalPlan.tryBuild({ repeats: 4 })).toBeNull();
  });
});

describe('weight units', () => {
  test('converts with the exact pound definition', () => {
    expect(convertWeight(100, 'kg', 'lb')).toBeCloseTo(220.462, 3);
    expect(convertWeight(45, 'lb', 'kg')).toBeCloseTo(20.412, 3);
    expect(convertWeight(60, 'kg', 'kg')).toBe(60);
  });

  test('rounds converted loads to what a gym can set up', () => {
    expect(convertToLoadable(60, 'kg', 'lb')).toBe(132.5);
    expect(convertToLoadable(135, 'lb', 'kg')).toBe(61);
    expect(convertToLoadable(225, 'lb', 'kg')).toBe(102);
  });
});

describe('planSession', () => {
  test('lower A week 1 resolves primary lift and estimates duration', () => {
    const program = buildAthleticPrepProgram();
    const t = program.templates.find((t) => t.key === 'lower_a')!;
    const plan = planSession({
      name: t.name,
      type: t.type,
      weekNumber: 1,
      week: program.weeks[0],
      exercises: t.exercises!.map((e, i) => ({
        templateExerciseId: String(i),
        exerciseId: e.exerciseKey!,
        name: e.exerciseKey!,
        isMobility: false,
        template: e.prescription,
      })),
      cardio: [],
    });
    expect(plan.exercises[0].prescription.sets).toBe(2);
    expect(targetRir(plan)).toEqual([4, 5]);
    expect(plan.estimatedMinutes).toBeGreaterThan(0);
  });
});
