import type { CardioModality, LoadType, PrescriptionRole, SessionType } from './enums.ts';
import {
  isActiveInWeek,
  resolvePrescription,
  unperiodized,
  type PrescriptionTemplate,
  type ResolvedPrescription,
  type WeekRule,
} from './periodization.ts';

/**
 * Rough session length for planning, shown as "≈ N min".
 *
 * Assumptions (not measurements): ~40 s of work per strength set, ~4 s per
 * rep or the prescribed hold for mobility work, 60 s rest when none is
 * prescribed, no rest after the last set, plus planned cardio minutes.
 */
export const DurationEstimate = {
  workSecondsPerSet: 40,
  defaultRestSeconds: 60,
  secondsPerMobilityRep: 4,
} as const;

export function strengthMinutes(items: Iterable<ResolvedPrescription>, cardioMinutes = 0): number {
  let seconds = 0;
  for (const p of items) {
    const rest = p.restSeconds ?? DurationEstimate.defaultRestSeconds;
    seconds += p.sets * DurationEstimate.workSecondsPerSet + (p.sets - 1) * rest;
  }
  return Math.ceil(seconds / 60) + cardioMinutes;
}

export function mobilityMinutes(items: Iterable<PrescriptionTemplate>): number {
  let seconds = 0;
  for (const p of items) {
    const sides = p.perSide ? 2 : 1;
    const perSet = p.durationSeconds ?? (p.baseRepsMax ?? p.baseRepsMin ?? 10) * DurationEstimate.secondsPerMobilityRep;
    seconds += p.baseSets * sides * perSet + 15;
  }
  return Math.ceil(seconds / 60);
}

export interface PlannedExercise {
  templateExerciseId: string;
  exerciseId: string;
  name: string;
  isMobility: boolean;
  role: PrescriptionRole;
  prescription: ResolvedPrescription;
  loadType: LoadType | null;
  notes: string | null;
}

export interface PlannedCardio {
  modality: CardioModality;
  description: string;
  targetMinutes?: number | null;
  warmupMinutes?: number | null;
  cooldownMinutes?: number | null;
  repeats?: number | null;
  workSeconds?: number | null;
  recoverySeconds?: number | null;
}

export interface SessionPlan {
  name: string;
  focus: string | null;
  type: SessionType;
  weekNumber: number;
  week: WeekRule | null;
  exercises: PlannedExercise[];
  cardio: PlannedCardio[];
  /** Null when the plan has nothing to time (e.g. cardio "per tolerance"). */
  estimatedMinutes: number | null;
  notes: string | null;
}

/** Target RIR shown for a session; only meaningful for strength work. */
export function targetRir(plan: SessionPlan): [number, number] | null {
  return plan.type === 'strength' && plan.week ? [plan.week.rirMin, plan.week.rirMax] : null;
}

/** Raw template row with display data, as read from storage. */
export interface TemplateExerciseInput {
  templateExerciseId: string;
  exerciseId: string;
  name: string;
  isMobility: boolean;
  template: PrescriptionTemplate;
  loadType?: LoadType | null;
  notes?: string | null;
}

export function planSession(args: {
  name: string;
  focus?: string | null;
  notes?: string | null;
  type: SessionType;
  weekNumber: number;
  week: WeekRule | null;
  exercises: TemplateExerciseInput[];
  cardio: PlannedCardio[];
}): SessionPlan {
  const { type, weekNumber, week, exercises, cardio } = args;
  const planned: PlannedExercise[] = [];
  for (const e of exercises) {
    if (!isActiveInWeek(e.template, weekNumber)) continue;
    const resolved = e.isMobility || week == null ? unperiodized(e.template) : resolvePrescription(e.template, week);
    if (resolved == null) continue;
    planned.push({
      templateExerciseId: e.templateExerciseId,
      exerciseId: e.exerciseId,
      name: e.name,
      isMobility: e.isMobility,
      role: e.template.role,
      prescription: resolved,
      loadType: e.loadType ?? null,
      notes: e.notes ?? null,
    });
  }

  const cardioKnown = cardio.every((c) => c.targetMinutes != null);
  const cardioMinutes = cardio.reduce((sum, c) => sum + (c.targetMinutes ?? 0), 0);
  let minutes: number | null;
  switch (type) {
    case 'strength':
      minutes = planned.length === 0 ? null : strengthMinutes(planned.map((p) => p.prescription), cardioMinutes);
      break;
    case 'mobility':
      minutes = mobilityMinutes(exercises.filter((e) => isActiveInWeek(e.template, weekNumber)).map((e) => e.template));
      break;
    case 'conditioning':
    case 'soccer':
      minutes = cardio.length > 0 && cardioKnown ? cardioMinutes : null;
      break;
    case 'rest':
      minutes = null;
      break;
  }

  return {
    name: args.name,
    focus: args.focus ?? null,
    notes: args.notes ?? null,
    type,
    weekNumber,
    week,
    exercises: planned,
    cardio,
    estimatedMinutes: minutes,
  };
}
