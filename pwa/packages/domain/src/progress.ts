import type { ScheduledStatus } from './enums.ts';
import { daysUntil, isAfter, isBefore, type LocalDate } from './localDate.ts';
import { weekOf } from './schedule.ts';

export interface AdherenceEntry {
  date: LocalDate;
  status: ScheduledStatus;
  rescheduled?: boolean;
}

export interface AdherenceSummary {
  /** Scheduled sessions whose date is on or before the reference date. */
  due: number;
  completed: number;
  partial: number;
  skipped: number;
  rescheduled: number;
  /** Due sessions still without an outcome (scheduled or in progress). */
  pending: number;
  /** completed / due × 100; null when nothing is due yet. */
  percent: number | null;
}

/**
 * Adherence = completed scheduled sessions / scheduled sessions × 100,
 * counting only sessions due on or before [asOf].
 */
export function summarizeAdherence(entries: Iterable<AdherenceEntry>, asOf: LocalDate): AdherenceSummary {
  let due = 0, completed = 0, partial = 0, skipped = 0, rescheduled = 0, pending = 0;
  for (const e of entries) {
    if (isAfter(e.date, asOf)) continue;
    due++;
    if (e.rescheduled) rescheduled++;
    switch (e.status) {
      case 'completed': completed++; break;
      case 'partial': partial++; break;
      case 'skipped': skipped++; break;
      case 'scheduled':
      case 'inProgress': pending++; break;
    }
  }
  return { due, completed, partial, skipped, rescheduled, pending, percent: due === 0 ? null : (completed / due) * 100 };
}

export interface PhaseSpan {
  number: number;
  name: string;
  startWeek: number;
  endWeek: number;
}

export interface ScheduleItem {
  id: string;
  date: LocalDate;
  status: ScheduledStatus;
  name: string;
  weekNumber: number;
}

export type ProgramTimeline = 'notStarted' | 'running' | 'finished';

export interface ProgramProgress {
  timeline: ProgramTimeline;
  /** 1-based week, or null before the start / after the end. */
  currentWeek: number | null;
  durationWeeks: number;
  phase: PhaseSpan | null;
  daysUntilStart: number;
  /** Calendar time elapsed, 0..1. */
  elapsedFraction: number;
  completedSessions: number;
  totalSessions: number;
  nextSession: ScheduleItem | null;
  weeksRemaining: number;
}

export function computeProgress(args: {
  start: LocalDate;
  durationWeeks: number;
  phases: PhaseSpan[];
  schedule: ScheduleItem[];
  today: LocalDate;
}): ProgramProgress {
  const { start, durationWeeks, phases, schedule, today } = args;
  const totalDays = durationWeeks * 7;
  const elapsedDays = daysUntil(start, today);
  const week = weekOf(start, durationWeeks, today);
  const timeline: ProgramTimeline = elapsedDays < 0 ? 'notStarted' : week == null ? 'finished' : 'running';

  let phase: PhaseSpan | null = null;
  if (week != null) for (const p of phases) if (week >= p.startWeek && week <= p.endWeek) phase = p;

  let next: ScheduleItem | null = null;
  for (const s of schedule) {
    const open = s.status === 'scheduled' || s.status === 'inProgress';
    if (open && !isBefore(s.date, today) && (next == null || isBefore(s.date, next.date))) next = s;
  }

  const weeksRemaining = timeline === 'notStarted' ? durationWeeks : timeline === 'running' ? durationWeeks - week! : 0;

  return {
    timeline,
    currentWeek: week,
    durationWeeks,
    phase,
    daysUntilStart: elapsedDays < 0 ? -elapsedDays : 0,
    elapsedFraction: Math.min(1, Math.max(0, elapsedDays / totalDays)),
    completedSessions: schedule.filter((s) => s.status === 'completed').length,
    totalSessions: schedule.length,
    nextSession: next,
    weeksRemaining,
  };
}
