import type { LoadType, WeightUnit } from './enums.ts';
import type { PreviousPerformanceDto } from './api.ts';
import { convertToLoadable, loadableIncrement } from './weightUnits.ts';

export type LoadSuggestionKind = 'increase' | 'hold' | 'decrease';

/** Why a load is suggested; the UI localizes each code. */
export type LoadSuggestionReason = 'allRepsAtTarget' | 'rirAboveTarget' | 'missedReps' | 'deloadWeek' | 'noRirRecorded';

export interface LoadSuggestion {
  kind: LoadSuggestionKind;
  weight: number;
  unit: WeightUnit;
  reasons: LoadSuggestionReason[];
}

export interface SuggestLoadInput {
  loadType: LoadType;
  /** Targets of the row being logged. Kept for callers; the rule judges the previous targets. */
  repsMin?: number | null;
  repsMax?: number | null;
  rirMin?: number | null;
  rirMax?: number | null;
  isDeloadWeek: boolean;
  previous: PreviousPerformanceDto | null;
  /** Unit to suggest in: the unit of the previous sets or the athlete's preferred one. */
  unit: WeightUnit;
}

/** Load added after a session that went well, by load type and unit. */
export function loadIncrement(loadType: LoadType, unit: WeightUnit): number | null {
  const kg = unit === 'kg';
  switch (loadType) {
    case 'barbellTotal':
    case 'bodyweightPlusLoad':
      return kg ? 2.5 : 5;
    case 'dumbbellEach':
      return kg ? 2 : 5;
    case 'machine':
      return kg ? 5 : 10;
    default:
      return null;
  }
}

const DELOAD_FACTOR = 0.9;

/**
 * Suggests the load for the next session of an exercise from the previous one.
 * Returns null when there is nothing meaningful to suggest (no history, no
 * recorded weight, or a load type that is not "more weight = harder").
 * A suggestion only: it is never applied automatically.
 */
export function suggestLoad(input: SuggestLoadInput): LoadSuggestion | null {
  const { loadType, isDeloadWeek, previous, unit } = input;
  const inc = loadIncrement(loadType, unit);
  if (!previous || inc == null) return null;

  const weights = previous.sets.flatMap((s) =>
    s.weight == null ? [] : [s.unit === unit ? s.weight : convertToLoadable(s.weight, s.unit, unit)],
  );
  if (weights.length === 0) return null;
  const base = Math.max(...weights);

  if (isDeloadWeek) {
    const step = loadableIncrement(unit);
    const weight = Math.min(base, Math.round((base * DELOAD_FACTOR) / step) * step);
    return { kind: 'decrease', weight, unit, reasons: ['deloadWeek'] };
  }

  const sets = previous.sets;
  const { targetRepsMin: repsMin, targetRepsMax: repsMax, targetRirMin: rirMin } = previous;
  const below = (reps: number | null) => repsMin != null && reps != null && reps < repsMin;

  const belowSets = sets.filter((s) => below(s.reps));
  const rirZeroBelow = belowSets.some((s) => s.rir === 0);
  if (belowSets.length >= 2 || rirZeroBelow) {
    return { kind: 'decrease', weight: Math.max(0, base - inc), unit, reasons: ['missedReps'] };
  }

  const allDone = sets.length >= (previous.targetSets ?? sets.length);
  const allAtMax = repsMax == null || sets.every((s) => s.reps != null && s.reps >= repsMax);
  const recorded = sets.flatMap((s) => (s.rir == null ? [] : [s.rir]));
  const rirOk = rirMin == null || recorded.every((r) => r >= rirMin);
  if (allDone && allAtMax && rirOk) {
    const reasons: LoadSuggestionReason[] = ['allRepsAtTarget'];
    if (recorded.length === 0) reasons.push('noRirRecorded');
    else if (rirMin != null) reasons.push('rirAboveTarget');
    return { kind: 'increase', weight: base + inc, unit, reasons };
  }

  return { kind: 'hold', weight: base, unit, reasons: [] };
}
