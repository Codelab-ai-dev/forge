import { addDays, startOfWeek, type LocalDate, type ScheduledStatus, type ScheduledWorkoutDto } from '@forge/domain';

/** What one day of the week strip shows. */
export type DayMark = ScheduledStatus | 'none';

export interface WeekDay {
  date: LocalDate;
  isToday: boolean;
  /** Training sessions of the day (rest entries excluded), in schedule order. */
  sessions: ScheduledWorkoutDto[];
  mark: DayMark;
}

export interface WeekSummary {
  days: WeekDay[];
  /** Training sessions scheduled this week. */
  total: number;
  /** Completed or partial: the same "done" the server uses for adherence. */
  done: number;
}

const markOrder: ScheduledStatus[] = ['inProgress', 'scheduled', 'skipped', 'partial', 'completed'];

/** The day's mark is its least finished session, so an open session is never hidden by a done one. */
function dayMark(sessions: ScheduledWorkoutDto[]): DayMark {
  if (sessions.length === 0) return 'none';
  return markOrder.find((m) => sessions.some((s) => s.status === m)) ?? 'none';
}

export function isTraining(s: ScheduledWorkoutDto): boolean {
  return s.sessionType !== 'rest';
}

/** Monday-to-Sunday view of the week containing `today`. */
export function buildWeek(on: (d: LocalDate) => ScheduledWorkoutDto[], today: LocalDate): WeekSummary {
  const monday = startOfWeek(today);
  const days = Array.from({ length: 7 }, (_, i) => {
    const date = addDays(monday, i);
    const sessions = on(date).filter(isTraining);
    return { date, isToday: date === today, sessions, mark: dayMark(sessions) };
  });
  const all = days.flatMap((d) => d.sessions);
  return {
    days,
    total: all.length,
    done: all.filter((s) => s.status === 'completed' || s.status === 'partial').length,
  };
}

/** Today's training sessions, open ones first. */
export function todaySessions(on: (d: LocalDate) => ScheduledWorkoutDto[], today: LocalDate): ScheduledWorkoutDto[] {
  const rank = (s: ScheduledWorkoutDto) => (s.status === 'inProgress' ? 0 : s.status === 'scheduled' ? 1 : 2);
  return on(today)
    .filter(isTraining)
    .map((s, i) => ({ s, i }))
    .sort((a, b) => rank(a.s) - rank(b.s) || a.i - b.i)
    .map((x) => x.s);
}
