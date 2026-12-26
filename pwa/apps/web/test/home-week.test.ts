import { describe, expect, it } from 'vitest';
import type { LocalDate, ScheduledWorkoutDto } from '@forge/domain';
import { buildWeek, todaySessions } from '../src/screens/home/week.ts';

let n = 0;
const s = (scheduledDate: string, status: ScheduledWorkoutDto['status'], sessionType: ScheduledWorkoutDto['sessionType'] = 'strength') =>
  ({
    id: `s${++n}`,
    programId: 'p',
    templateId: null,
    cycle: 1,
    weekNumber: 3,
    nameSnapshot: `S${n}`,
    sessionType,
    scheduledDate,
    originalDate: scheduledDate,
    status,
  }) as ScheduledWorkoutDto;

const byDate = (items: ScheduledWorkoutDto[]) => (d: LocalDate) => items.filter((x) => x.scheduledDate === d);

describe('home week strip', () => {
  it('spans Monday to Sunday of today and counts completed or partial as done', () => {
    const items = [
      s('2026-12-21', 'completed'),
      s('2026-12-22', 'partial'),
      s('2026-12-23', 'scheduled', 'rest'),
      s('2026-12-24', 'scheduled'),
      s('2026-12-25', 'skipped'),
      s('2026-12-20', 'completed'), // previous week
    ];
    const w = buildWeek(byDate(items), '2026-12-23' as LocalDate);
    expect(w.days.map((d) => d.date)).toEqual([
      '2026-12-21', '2026-12-22', '2026-12-23', '2026-12-24', '2026-12-25', '2026-12-26', '2026-12-27',
    ]);
    expect(w.days.map((d) => d.mark)).toEqual(['completed', 'partial', 'none', 'scheduled', 'skipped', 'none', 'none']);
    expect(w.days.find((d) => d.isToday)?.date).toBe('2026-12-23');
    expect(w).toMatchObject({ total: 4, done: 2 });
  });

  it('marks a day by its least finished session', () => {
    const items = [s('2026-12-21', 'completed'), s('2026-12-21', 'inProgress')];
    expect(buildWeek(byDate(items), '2026-12-21' as LocalDate).days[0].mark).toBe('inProgress');
  });

  it('puts open sessions of today first and leaves rest entries out', () => {
    const items = [s('2026-12-23', 'completed'), s('2026-12-23', 'scheduled', 'rest'), s('2026-12-23', 'scheduled')];
    expect(todaySessions(byDate(items), '2026-12-23' as LocalDate).map((x) => x.status)).toEqual(['scheduled', 'completed']);
  });
});
