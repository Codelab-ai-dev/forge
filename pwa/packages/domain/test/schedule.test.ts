import { describe, expect, test } from 'vitest';
import {
  addDays,
  generateSchedule,
  isBefore,
  isAfter,
  isoWeekday,
  legConflictOnDate,
  legSpacingConflicts,
  localDate,
  weekOf,
  type TemplateSlot,
} from '../src/index.ts';

const week: TemplateSlot[] = [
  { templateId: 'lowerA', weekday: 1, isLegDemanding: true },
  { templateId: 'upperA', weekday: 2 },
  { templateId: 'mobility', weekday: 3 },
  { templateId: 'lowerB', weekday: 4, isLegDemanding: true },
  { templateId: 'upperB', weekday: 5 },
  { templateId: 'conditioning', weekday: 6 },
];

describe('generateSchedule', () => {
  test('Monday start: 16 weeks × 6 sessions on their weekdays', () => {
    const start = localDate(2026, 11, 2);
    const slots = generateSchedule({ start, durationWeeks: 16, templates: week });
    expect(slots).toHaveLength(96);
    expect(slots[0].date).toBe(start);
    expect(slots[0].templateId).toBe('lowerA');
    expect(slots.at(-1)!.date).toBe('2027-02-20');
    for (const s of slots) expect(isoWeekday(s.date)).toBe(week.find((t) => t.templateId === s.templateId)!.weekday);
  });

  test('mid-week start keeps complete weeks and nothing before start', () => {
    const start = localDate(2026, 10, 22); // Thursday
    const slots = generateSchedule({ start, durationWeeks: 16, templates: week });
    expect(slots.every((s) => !isBefore(s.date, start))).toBe(true);
    const week1 = slots.filter((s) => s.weekNumber === 1);
    expect(week1).toHaveLength(6);
    expect(week1[0].templateId).toBe('lowerB');
    expect(week1[0].date).toBe(start);
    expect(week1.every((s) => !isAfter(s.date, addDays(start, 6)))).toBe(true);
  });

  test('crosses month and year boundaries and DST dates', () => {
    const slots = generateSchedule({ start: localDate(2026, 10, 26), durationWeeks: 2, templates: week });
    expect(slots.map((s) => s.date)).toContain('2026-11-02');
    expect(addDays('2026-12-31', 1)).toBe('2027-01-01');
  });

  test('weekOf maps dates to program weeks', () => {
    const start = localDate(2026, 10, 22);
    expect(weekOf(start, 16, addDays(start, -1))).toBeNull();
    expect(weekOf(start, 16, start)).toBe(1);
    expect(weekOf(start, 16, addDays(start, 6))).toBe(1);
    expect(weekOf(start, 16, addDays(start, 7))).toBe(2);
    expect(weekOf(start, 16, addDays(start, 111))).toBe(16);
    expect(weekOf(start, 16, addDays(start, 112))).toBeNull();
  });

  test('templates restricted to a week window', () => {
    const slots = generateSchedule({
      start: localDate(2026, 11, 2),
      durationWeeks: 4,
      templates: [{ templateId: 'late', weekday: 1, fromWeek: 3 }],
    });
    expect(slots.map((s) => s.weekNumber)).toEqual([3, 4]);
  });
});

describe('leg spacing', () => {
  test('default layout has no conflicts', () => {
    expect(legSpacingConflicts(week)).toEqual([]);
  });

  test('consecutive leg days conflict, including Sunday → Monday', () => {
    expect(
      legSpacingConflicts([
        { templateId: 'a', weekday: 1, isLegDemanding: true },
        { templateId: 'b', weekday: 2, isLegDemanding: true },
      ]),
    ).toHaveLength(1);
    expect(
      legSpacingConflicts([
        { templateId: 'a', weekday: 7, isLegDemanding: true },
        { templateId: 'b', weekday: 1, isLegDemanding: true },
      ]),
    ).toHaveLength(1);
  });

  test('date-level check for rescheduling', () => {
    const mon = localDate(2026, 11, 2);
    expect(legConflictOnDate(mon, [addDays(mon, 1)])).toBe(true);
    expect(legConflictOnDate(mon, [addDays(mon, 2)])).toBe(false);
  });
});
