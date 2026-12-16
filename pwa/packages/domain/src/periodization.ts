import type { PrescriptionRole } from './enums.ts';

/** Week-level rules of a program (sets, reps and RIR for main lifts). */
export interface WeekRule {
  weekNumber: number;
  phaseNumber: number;
  mainSetsMin: number;
  mainSetsMax: number;
  mainRepsMin: number;
  mainRepsMax: number;
  rirMin: number;
  rirMax: number;
  accessorySetsCap: number;
  isDeload?: boolean;
  cardioTargetMinutes?: number | null;
  notes?: string | null;
}

/** Target prescription of one exercise inside a workout template. */
export interface PrescriptionTemplate {
  role: PrescriptionRole;
  baseSets: number;
  baseRepsMin?: number | null;
  baseRepsMax?: number | null;
  durationSeconds?: number | null;
  distanceMeters?: number | null;
  restSeconds?: number | null;
  perSide?: boolean;
  fromWeek?: number | null;
  toWeek?: number | null;
}

export function isActiveInWeek(t: Pick<PrescriptionTemplate, 'fromWeek' | 'toWeek'>, week: number): boolean {
  return (t.fromWeek == null || week >= t.fromWeek) && (t.toWeek == null || week <= t.toWeek);
}

/** Why the engine produced a given value; localized by the UI. */
export type PrescriptionNote =
  | 'weekRuleApplied'
  | 'extraSetsIfTolerated'
  | 'setsCappedByWeek'
  | 'templateRepsKept'
  | 'deloadWeek';

export interface ResolvedPrescription {
  sets: number;
  /** Extra sets the week permits when recovery allows; never prescribed by default. */
  optionalExtraSets: number;
  repsMin: number | null;
  repsMax: number | null;
  rirMin: number | null;
  rirMax: number | null;
  restSeconds: number | null;
  durationSeconds: number | null;
  distanceMeters: number | null;
  perSide: boolean;
  notes: PrescriptionNote[];
}

/**
 * Adapts template targets to the current program week.
 *
 * - primary: sets, reps and RIR from the week; prescribes the minimum sets.
 * - secondary: template reps; sets from the week but never above the
 *   template target; RIR from the week.
 * - accessory: template reps; sets capped by the week; RIR from the week.
 *
 * Mobility work is not periodized and should not be passed here.
 * Returns null when the prescription does not apply to the week.
 */
export function resolvePrescription(template: PrescriptionTemplate, week: WeekRule): ResolvedPrescription | null {
  if (!isActiveInWeek(template, week.weekNumber)) return null;

  const notes: PrescriptionNote[] = [];
  if (week.isDeload) notes.push('deloadWeek');

  let sets: number;
  let extra = 0;
  let repsMin = template.baseRepsMin ?? null;
  let repsMax = template.baseRepsMax ?? null;

  switch (template.role) {
    case 'primary':
      sets = week.mainSetsMin;
      extra = week.mainSetsMax - week.mainSetsMin;
      repsMin = week.mainRepsMin;
      repsMax = week.mainRepsMax;
      notes.push('weekRuleApplied');
      break;
    case 'secondary':
      sets = Math.min(week.mainSetsMin, template.baseSets);
      extra = Math.min(week.mainSetsMax, template.baseSets) - sets;
      if (sets < template.baseSets) notes.push('setsCappedByWeek');
      notes.push('templateRepsKept');
      break;
    case 'accessory':
      sets = Math.min(template.baseSets, week.accessorySetsCap);
      if (sets < template.baseSets) notes.push('setsCappedByWeek');
      notes.push('templateRepsKept');
      break;
  }
  if (extra > 0) notes.push('extraSetsIfTolerated');

  return {
    sets,
    optionalExtraSets: Math.max(0, extra),
    repsMin,
    repsMax,
    rirMin: week.rirMin,
    rirMax: week.rirMax,
    restSeconds: template.restSeconds ?? null,
    durationSeconds: template.durationSeconds ?? null,
    distanceMeters: template.distanceMeters ?? null,
    perSide: template.perSide ?? false,
    notes,
  };
}

/** Mobility and programs without week rules use the template as is. */
export function unperiodized(t: PrescriptionTemplate): ResolvedPrescription {
  return {
    sets: t.baseSets,
    optionalExtraSets: 0,
    repsMin: t.baseRepsMin ?? null,
    repsMax: t.baseRepsMax ?? null,
    rirMin: null,
    rirMax: null,
    restSeconds: t.restSeconds ?? null,
    durationSeconds: t.durationSeconds ?? null,
    distanceMeters: t.distanceMeters ?? null,
    perSide: t.perSide ?? false,
    notes: [],
  };
}
