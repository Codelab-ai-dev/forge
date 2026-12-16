import { DEFAULT_REST_SECONDS, type LiveExerciseDto, type LiveSessionDto } from '@forge/domain';

// Pure helpers of the live strength screen (mirror LiveExercise in the Android app).

export const completedSets = (e: LiveExerciseDto) => e.sets.filter((s) => s.status === 'completed');
export const nextPlanned = (e: LiveExerciseDto) => e.sets.find((s) => s.status === 'planned') ?? null;
export const isDone = (e: LiveExerciseDto) => completedSets(e).length > 0 && nextPlanned(e) == null;
export const restOf = (e: LiveExerciseDto) => e.row.targetRestSeconds ?? DEFAULT_REST_SECONDS;
export const usesWeight = (e: LiveExerciseDto) => e.row.loadType !== 'bodyweight' && e.row.loadType !== 'band';

export type Measure = 'reps' | 'seconds' | 'meters';
export function measureOf(e: LiveExerciseDto): Measure {
  const ref = e.sets[0];
  if (ref?.distanceMeters != null) return 'meters';
  if (ref?.durationSeconds != null && ref.targetReps == null) return 'seconds';
  return 'reps';
}

export const range = (a: number | null, b: number | null) => {
  if (a == null && b == null) return '';
  if (a == null || b == null || a === b) return String(a ?? b);
  return `${a}–${b}`;
};

/** First exercise with sets left: the one the session is "at". */
export const currentExercise = (live: LiveSessionDto): LiveExerciseDto | null => live.exercises.find((e) => !isDone(e)) ?? null;

/**
 * Exercise shown in the dock. `openId` is the card the athlete tapped; null or ''
 * (nothing tapped / all collapsed) follows the session. With everything done the
 * last exercise stays available for extra sets.
 */
export function dockExercise(live: LiveSessionDto, openId: string | null): LiveExerciseDto | null {
  const picked = openId ? live.exercises.find((e) => e.row.id === openId) : undefined;
  return picked ?? currentExercise(live) ?? live.exercises.at(-1) ?? null;
}

/** Exercise the athlete returns to after resting from a set of [e]. */
export function nextAfter(live: LiveSessionDto, e: LiveExerciseDto): LiveExerciseDto {
  const remaining = e.sets.filter((s) => s.status === 'planned');
  if (remaining.length > 1 || nextPlanned(e) == null) return e;
  const i = live.exercises.findIndex((x) => x.row.id === e.row.id);
  return live.exercises.slice(i + 1).find((x) => !isDone(x)) ?? e;
}

export type DockMode = 'resting' | 'ready' | 'extra' | 'done';

/**
 * Dock state machine. resting wins; otherwise ready when the shown exercise has a
 * planned set, done when the whole session is complete, extra for an exercise
 * with no planned sets left while others remain.
 */
export function dockMode(input: { resting: boolean; hasNext: boolean; allDone: boolean }): DockMode {
  if (input.resting) return 'resting';
  if (input.hasNext) return 'ready';
  return input.allDone ? 'done' : 'extra';
}

/** Neighbouring exercise by offset (-1 / +1), null at the ends. */
export function neighbour(live: LiveSessionDto, id: string, delta: -1 | 1): LiveExerciseDto | null {
  const i = live.exercises.findIndex((e) => e.row.id === id);
  if (i < 0) return null;
  return live.exercises[i + delta] ?? null;
}

/** Puts the most-used control on the dominant-hand side: items are listed for right-handed, reversed for left. */
export function handOrder<T>(hand: 'right' | 'left', items: readonly T[]): T[] {
  return hand === 'left' ? [...items].reverse() : [...items];
}

/** Coarse key for screen-reader announcements of the rest countdown (changes every 30 s, then at 10 s and at the end). */
export function restAnnounceKey(remaining: number, over: boolean, paused: boolean): string {
  if (over) return 'over';
  if (paused) return `paused-${Math.ceil(remaining / 30)}`;
  if (remaining <= 10) return 'last10';
  return `t-${Math.ceil(remaining / 30)}`;
}
