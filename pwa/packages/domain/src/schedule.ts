import { addDays, compareDates, daysUntil, isoWeekday, type LocalDate } from './localDate.ts';

/** Minimal template data needed to place sessions on the calendar. */
export interface TemplateSlot {
  templateId: string;
  /** ISO weekday 1 (Monday) … 7 (Sunday). */
  weekday: number;
  isLegDemanding?: boolean;
  fromWeek?: number | null;
  toWeek?: number | null;
}

export interface ScheduledSlot {
  templateId: string;
  weekNumber: number;
  date: LocalDate;
}

/**
 * Places template sessions on dates.
 *
 * Program week n is the 7-day block starting at `start + 7·(n-1)`. Each
 * template falls on the first day of that block matching its weekday. A
 * mid-week start therefore yields complete weeks, and no session is ever
 * scheduled before the start date.
 */
export function generateSchedule(args: {
  start: LocalDate;
  durationWeeks: number;
  templates: TemplateSlot[];
}): ScheduledSlot[] {
  const result: ScheduledSlot[] = [];
  for (let week = 1; week <= args.durationWeeks; week++) {
    const blockStart = addDays(args.start, 7 * (week - 1));
    const blockWeekday = isoWeekday(blockStart);
    for (const t of args.templates) {
      if (t.fromWeek != null && week < t.fromWeek) continue;
      if (t.toWeek != null && week > t.toWeek) continue;
      const offset = (t.weekday - blockWeekday + 7) % 7;
      result.push({ templateId: t.templateId, weekNumber: week, date: addDays(blockStart, offset) });
    }
  }
  // Stable sort keeps template order within a day.
  return result.sort((a, b) => compareDates(a.date, b.date));
}

/** Program week containing [date], or null outside the program. */
export function weekOf(start: LocalDate, durationWeeks: number, date: LocalDate): number | null {
  const days = daysUntil(start, date);
  if (days < 0) return null;
  const week = Math.floor(days / 7) + 1;
  return week > durationWeeks ? null : week;
}

export interface LegSpacingConflict {
  first: string;
  second: string;
}

/** Demanding lower-body sessions need at least one day between them. Weekdays wrap. */
export function legSpacingConflicts(templates: TemplateSlot[]): LegSpacingConflict[] {
  const legs = templates.filter((t) => t.isLegDemanding);
  const conflicts: LegSpacingConflict[] = [];
  for (let i = 0; i < legs.length; i++) {
    for (let j = i + 1; j < legs.length; j++) {
      const diff = Math.abs(legs[i].weekday - legs[j].weekday);
      const circular = diff > 3 ? 7 - diff : diff;
      if (circular <= 1) conflicts.push({ first: legs[i].templateId, second: legs[j].templateId });
    }
  }
  return conflicts;
}

/** Whether a demanding leg session on [date] collides with any of [otherLegDates]. */
export function legConflictOnDate(date: LocalDate, otherLegDates: Iterable<LocalDate>): boolean {
  for (const d of otherLegDates) if (Math.abs(daysUntil(date, d)) <= 1) return true;
  return false;
}
