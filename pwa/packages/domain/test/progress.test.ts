import { describe, expect, test } from 'vitest';
import {
  addDays,
  buildAthleticPrepProgram,
  computeProgress,
  intervalBlockMinutes,
  localDate,
  parseLocalDate,
  splitCardioRemainder,
  startOfWeek,
  summarizeAdherence,
  type PhaseSpan,
  type ScheduledStatus,
  type ScheduleItem,
} from '../src/index.ts';

describe('summarizeAdherence', () => {
  const d = localDate(2026, 11, 2);

  test('only counts sessions due by the reference date', () => {
    const s = summarizeAdherence(
      [
        { date: d, status: 'completed' },
        { date: addDays(d, 1), status: 'partial' },
        { date: addDays(d, 2), status: 'skipped' },
        { date: addDays(d, 3), status: 'completed', rescheduled: true },
        { date: addDays(d, 4), status: 'scheduled' },
        { date: addDays(d, 9), status: 'scheduled' },
      ],
      addDays(d, 4),
    );
    expect(s).toMatchObject({ due: 5, completed: 2, partial: 1, skipped: 1, rescheduled: 1, pending: 1 });
    expect(s.percent).toBeCloseTo(40);
  });

  test('is undefined before anything is due', () => {
    const s = summarizeAdherence([{ date: d, status: 'scheduled' }], addDays(d, -1));
    expect(s.due).toBe(0);
    expect(s.percent).toBeNull();
  });
});

describe('cardio distribution', () => {
  test('splits the remainder, extra minute first', () => {
    expect(splitCardioRemainder({ weeklyTargetMinutes: 35, fixedSessionMinutes: 20, flexibleSessions: 2 })).toEqual([8, 7]);
    expect(splitCardioRemainder({ weeklyTargetMinutes: 10, fixedSessionMinutes: 20, flexibleSessions: 2 })).toEqual([0, 0]);
  });

  test('interval block minutes include warm-up and cool-down', () => {
    expect(intervalBlockMinutes({ repeats: 6, workSeconds: 60, recoverySeconds: 120, warmupMinutes: 5, cooldownMinutes: 5 })).toBe(28);
  });

  test('seeded weeks 1–8 add up to the weekly targets', () => {
    const program = buildAthleticPrepProgram();
    for (const week of program.weeks.filter((w) => w.weekNumber <= 8)) {
      let total = 0;
      for (const t of program.templates)
        for (const c of t.cardio ?? [])
          if (c.fromWeek <= week.weekNumber && week.weekNumber <= c.toWeek) total += c.targetMinutes ?? 0;
      expect(total, `week ${week.weekNumber}`).toBe(week.cardioTargetMinutes);
    }
  });

  test('seeded interval targets match their structure', () => {
    const saturday = buildAthleticPrepProgram().templates.find((t) => t.key === 'conditioning')!;
    for (const c of saturday.cardio!.filter((c) => c.repeats != null)) {
      expect(
        intervalBlockMinutes({
          repeats: c.repeats!,
          workSeconds: c.workSeconds!,
          recoverySeconds: c.recoverySeconds!,
          warmupMinutes: c.warmupMinutes,
          cooldownMinutes: c.cooldownMinutes,
        }),
      ).toBe(c.targetMinutes);
    }
  });
});

describe('computeProgress', () => {
  const start = localDate(2026, 11, 2);
  const phases: PhaseSpan[] = [
    { number: 1, name: 'A', startWeek: 1, endWeek: 4 },
    { number: 2, name: 'B', startWeek: 5, endWeek: 8 },
  ];
  const item = (day: number, status: ScheduledStatus): ScheduleItem => ({
    id: String(day),
    date: addDays(start, day),
    status,
    name: `S${day}`,
    weekNumber: Math.floor(day / 7) + 1,
  });

  test('before start', () => {
    const p = computeProgress({ start, durationWeeks: 8, phases, schedule: [item(0, 'scheduled')], today: addDays(start, -3) });
    expect(p.timeline).toBe('notStarted');
    expect(p.daysUntilStart).toBe(3);
    expect(p.weeksRemaining).toBe(8);
    expect(p.nextSession!.id).toBe('0');
  });

  test('in phase 2, week 5', () => {
    const p = computeProgress({
      start,
      durationWeeks: 8,
      phases,
      schedule: [item(0, 'completed'), item(29, 'skipped'), item(30, 'scheduled'), item(31, 'scheduled')],
      today: addDays(start, 30),
    });
    expect(p.currentWeek).toBe(5);
    expect(p.phase!.number).toBe(2);
    expect(p.weeksRemaining).toBe(3);
    expect(p.completedSessions).toBe(1);
    expect(p.totalSessions).toBe(4);
    expect(p.nextSession!.id).toBe('30');
    expect(p.elapsedFraction).toBeCloseTo(30 / 56);
  });

  test('after the end', () => {
    const p = computeProgress({ start, durationWeeks: 8, phases, schedule: [], today: addDays(start, 56) });
    expect(p.timeline).toBe('finished');
    expect(p.weeksRemaining).toBe(0);
    expect(p.elapsedFraction).toBe(1);
  });
});

describe('LocalDate', () => {
  test('parses, formats and validates', () => {
    expect(addDays(parseLocalDate('2026-02-28'), 1)).toBe('2026-03-01');
    expect(() => localDate(2026, 2, 30)).toThrow(RangeError);
    expect(() => parseLocalDate('2026-2-1')).toThrow(RangeError);
    expect(startOfWeek(localDate(2026, 10, 22))).toBe('2026-10-19');
  });
});
