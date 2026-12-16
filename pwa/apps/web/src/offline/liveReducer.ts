import {
  DEFAULT_REST_SECONDS,
  restRemainingSeconds,
  type LiveExerciseDto,
  type LiveSessionDto,
  type LoadType,
  type LocalDate,
  type ScheduledStatus,
  type SessionMutation,
  type SessionPlan,
  type WeightUnit,
  type WorkoutSessionDto,
  type WorkoutSessionStatus,
  type WorkoutSetDto,
} from '@forge/domain';

/**
 * Applies a session mutation to cached state exactly as the server will
 * (apps/server/api/sessions.go), so the screen reacts instantly and keeps
 * working offline. When the queue drains, server state replaces this.
 */

/** Library data of an exercise, resolved by the caller so [applyLocal] stays pure and works offline. */
export interface ResolvedExercise {
  id: string;
  name: string;
  loadType: LoadType;
  isUnilateral: boolean;
}

export const SET_NOTE_MAX = 500;
export const SESSION_NOTE_MAX = 2000;

/** Trimmed note, null when blank, cut to [max] characters (as the server does). */
export function cleanNote(value: string | null | undefined, max: number): string | null {
  const v = (value ?? '').trim();
  return v === '' ? null : Array.from(v).slice(0, max).join('');
}

const OPEN: WorkoutSessionStatus[] = ['inProgress', 'paused'];
const ms = (iso: string) => Date.parse(iso);
const secondsBetween = (from: string, to: string) => Math.max(0, Math.floor((ms(to) - ms(from)) / 1000));
const plusSeconds = (iso: string, s: number) => new Date(ms(iso) + s * 1000).toISOString();

function withSession(state: LiveSessionDto, patch: Partial<WorkoutSessionDto>): LiveSessionDto {
  return { ...state, session: { ...state.session, ...patch } };
}

function withRest(state: LiveSessionDto, seconds: number, at: string): LiveSessionDto {
  return withSession(state, { restEndsAt: plusSeconds(at, seconds), restPausedRemainingSeconds: null });
}

function close(state: LiveSessionDto, status: WorkoutSessionStatus, at: string): LiveSessionDto {
  const s = state.session;
  return withSession(state, {
    status,
    endedAt: at,
    pausedAt: null,
    pausedTotalSeconds: s.pausedTotalSeconds + (s.pausedAt ? secondsBetween(s.pausedAt, at) : 0),
    restEndsAt: null,
    restPausedRemainingSeconds: null,
  });
}

function mapExercise(state: LiveSessionDto, id: string, fn: (e: LiveExerciseDto) => LiveExerciseDto): LiveSessionDto {
  return { ...state, exercises: state.exercises.map((e) => (e.row.id === id ? fn(e) : e)) };
}

/** Initial cached state of a cardio clock opened offline. */
export function cardioStartState(m: Extract<SessionMutation, { type: 'startCardio' }>, weekNumber: number | null): LiveSessionDto {
  return {
    session: {
      id: m.sessionId,
      scheduledWorkoutId: m.scheduledId,
      nameSnapshot: m.name,
      sessionType: 'conditioning',
      weekNumber,
      performedOn: m.performedOn,
      status: 'inProgress',
      startedAt: m.at,
      endedAt: null,
      pausedAt: null,
      pausedTotalSeconds: 0,
      restEndsAt: null,
      restPausedRemainingSeconds: null,
      notes: null,
    },
    exercises: [],
  };
}

/** Strength exercises of a plan, in the order the server creates them. */
export const strengthItems = (plan: SessionPlan) => plan.exercises.filter((e) => !e.isMobility);

/**
 * Initial cached state of a strength session opened offline: the same rows
 * the server snapshots from the plan, with the ids carried by [m].
 */
export function strengthStartState(
  m: Extract<SessionMutation, { type: 'startStrength' }>,
  plan: SessionPlan,
  scheduled: { nameSnapshot: string; weekNumber: number },
  unit: WeightUnit,
): LiveSessionDto {
  return {
    session: {
      id: m.sessionId,
      scheduledWorkoutId: m.scheduledId,
      nameSnapshot: scheduled.nameSnapshot,
      sessionType: 'strength',
      weekNumber: scheduled.weekNumber,
      performedOn: m.performedOn,
      status: 'inProgress',
      startedAt: m.at,
      endedAt: null,
      pausedAt: null,
      pausedTotalSeconds: 0,
      restEndsAt: null,
      restPausedRemainingSeconds: null,
      notes: null,
    },
    exercises: strengthItems(plan).map((e, i) => {
      const p = e.prescription;
      const rowId = m.exerciseIds[i];
      return {
        row: {
          id: rowId,
          exerciseId: e.exerciseId,
          nameSnapshot: e.name,
          loadType: e.loadType ?? 'bodyweight',
          isUnilateral: false,
          role: e.role,
          sortOrder: i,
          targetSets: p.sets,
          targetRepsMin: p.repsMin,
          targetRepsMax: p.repsMax,
          targetRirMin: p.rirMin,
          targetRirMax: p.rirMax,
          targetRestSeconds: p.restSeconds,
          notes: e.notes,
          substitutedExerciseId: null,
        },
        sets: m.setIds[i].map((id, n) => ({
          id,
          sessionExerciseId: rowId,
          setNumber: n + 1,
          setType: 'working' as const,
          status: 'planned' as const,
          weight: null,
          unit,
          targetReps: p.repsMax ?? p.repsMin,
          reps: null,
          durationSeconds: p.durationSeconds,
          distanceMeters: p.distanceMeters,
          perSide: p.perSide,
          restTargetSeconds: p.restSeconds,
          completedAt: null,
          rir: null,
          notes: null,
        })),
        lastWeight: null,
        lastUnit: null,
        previous: null,
        isDeloadWeek: false,
      };
    }),
  };
}

/**
 * [resolved] describes the exercise of a `substituteExercise` mutation (from
 * the cached library); without it the substitution cannot be applied locally.
 */
export function applyLocal(state: LiveSessionDto, m: SessionMutation, resolved?: ResolvedExercise | null): LiveSessionDto {
  const s = state.session;
  const at = m.at;
  const open = OPEN.includes(s.status);
  switch (m.type) {
    case 'startCardio':
    case 'startStrength':
    case 'logMobility':
    case 'logSoccer':
    case 'moveScheduled':
    case 'skipScheduled':
    case 'restoreScheduled':
      return state;
    case 'completeSet': {
      if (!open) return state;
      const exercise = state.exercises.find((e) => e.row.id === m.sessionExerciseId);
      if (!exercise) return state;
      const planned =
        exercise.sets.find((x) => x.id === m.setId && x.status === 'planned') ?? exercise.sets.find((x) => x.status === 'planned');
      const values: Partial<WorkoutSetDto> = {
        status: 'completed',
        weight: m.weight,
        reps: m.reps,
        durationSeconds: m.durationSeconds,
        distanceMeters: m.distanceMeters,
        completedAt: at,
        rir: m.rir ?? null,
        ...(m.unit ? { unit: m.unit } : {}),
      };
      const next = mapExercise(state, exercise.row.id, (e) => {
        if (planned) return { ...e, sets: e.sets.map((x) => (x.id === planned.id ? { ...x, ...values } : x)) };
        const last = e.sets.at(-1);
        const extra: WorkoutSetDto = {
          id: m.newSetId,
          sessionExerciseId: e.row.id,
          setNumber: (last?.setNumber ?? 0) + 1,
          setType: 'working',
          status: 'completed',
          weight: m.weight,
          unit: m.unit ?? last?.unit ?? 'kg',
          targetReps: null,
          reps: m.reps,
          durationSeconds: m.durationSeconds,
          distanceMeters: m.distanceMeters,
          perSide: last?.perSide ?? false,
          restTargetSeconds: e.row.targetRestSeconds,
          completedAt: at,
          rir: m.rir ?? null,
          notes: null,
        };
        return { ...e, sets: [...e.sets, extra] };
      });
      return withRest(next, exercise.row.targetRestSeconds ?? DEFAULT_REST_SECONDS, at);
    }
    case 'undoSet': {
      const exercise = state.exercises.find((e) => e.sets.some((x) => x.id === m.setId));
      if (!exercise) return state;
      return mapExercise(state, exercise.row.id, (e) => {
        const set = e.sets.find((x) => x.id === m.setId)!;
        if (set.setNumber > (e.row.targetSets ?? 0)) return { ...e, sets: e.sets.filter((x) => x.id !== m.setId) };
        return {
          ...e,
          sets: e.sets.map((x) => (x.id === m.setId ? { ...x, status: 'planned', weight: null, reps: null, completedAt: null, rir: null } : x)),
        };
      });
    }
    case 'startRest':
      return withRest(state, m.seconds, at);
    case 'adjustRest': {
      if (s.restPausedRemainingSeconds != null) {
        return withSession(state, {
          restPausedRemainingSeconds: Math.min(3600, Math.max(0, s.restPausedRemainingSeconds + m.deltaSeconds)),
        });
      }
      const remaining = restRemainingSeconds({ now: at, endsAt: s.restEndsAt });
      if (remaining == null) return state;
      const next = remaining + m.deltaSeconds;
      return next <= 0 ? withSession(state, { restEndsAt: null, restPausedRemainingSeconds: null }) : withRest(state, next, at);
    }
    case 'toggleRestPause': {
      if (s.restPausedRemainingSeconds != null) return withRest(state, s.restPausedRemainingSeconds, at);
      const remaining = restRemainingSeconds({ now: at, endsAt: s.restEndsAt });
      if (remaining == null || remaining === 0) return state;
      return withSession(state, { restEndsAt: null, restPausedRemainingSeconds: remaining });
    }
    case 'clearRest':
      return withSession(state, { restEndsAt: null, restPausedRemainingSeconds: null });
    case 'pause':
      return s.pausedAt == null && open ? withSession(state, { pausedAt: at, status: 'paused' }) : state;
    case 'resume':
      return s.pausedAt != null
        ? withSession(state, {
            pausedAt: null,
            pausedTotalSeconds: s.pausedTotalSeconds + secondsBetween(s.pausedAt, at),
            status: 'inProgress',
          })
        : state;
    case 'finishStrength': {
      if (!open) return state;
      const exercises = state.exercises.map((e) => ({
        ...e,
        sets: e.sets.map((x) => (x.status === 'planned' ? { ...x, status: 'skipped' as const } : x)),
      }));
      return close({ ...state, exercises }, finishedStatus(state), at);
    }
    case 'finishCardio':
      return open ? close(state, 'completed', at) : state;
    case 'discard':
      return open ? close(state, 'cancelled', at) : state;
    case 'setNote': {
      const exercise = state.exercises.find((e) => e.sets.some((x) => x.id === m.setId));
      if (!exercise) return state;
      const notes = cleanNote(m.notes, SET_NOTE_MAX);
      return mapExercise(state, exercise.row.id, (e) => ({ ...e, sets: e.sets.map((x) => (x.id === m.setId ? { ...x, notes } : x)) }));
    }
    case 'sessionNote':
      return withSession(state, { notes: cleanNote(m.notes, SESSION_NOTE_MAX) });
    case 'substituteExercise': {
      if (!open || !resolved || resolved.id !== m.exerciseId) return state;
      const exercise = state.exercises.find((e) => e.row.id === m.sessionExerciseId);
      if (!exercise || exercise.sets.some((x) => x.status === 'completed')) return state;
      const row = exercise.row;
      if (row.exerciseId === m.exerciseId) return state;
      const original = row.substitutedExerciseId ?? row.exerciseId;
      return mapExercise(state, row.id, (e) => ({
        ...e,
        row: {
          ...e.row,
          exerciseId: resolved.id,
          nameSnapshot: resolved.name,
          loadType: resolved.loadType,
          isUnilateral: resolved.isUnilateral,
          substitutedExerciseId: resolved.id === original ? null : original,
        },
        // History of the previous exercise does not apply; the server sends the new one.
        lastWeight: null,
        lastUnit: null,
        previous: null,
      }));
    }
  }
}

/** Outcome of finishing a strength session in [state]. */
export function finishedStatus(state: LiveSessionDto): WorkoutSessionStatus {
  const sets = state.exercises.flatMap((e) => e.sets);
  const skipped = sets.some((x) => x.status === 'planned');
  const done = sets.some((x) => x.status === 'completed');
  return !skipped && done ? 'completed' : 'partial';
}

/** Change a queued mutation makes to its scheduled workout. */
export interface ScheduledEffect {
  scheduledId: string;
  status?: ScheduledStatus;
  scheduledDate?: LocalDate;
}

/**
 * What [m] changes on the scheduled workout, if anything. Mirrors the
 * server's rules: only the day's main activity moves its status, and only
 * pending sessions move or get skipped.
 */
export function scheduledEffect(
  before: LiveSessionDto | null,
  m: SessionMutation,
  scheduled: { id: string; sessionType: string; status: ScheduledStatus } | null,
): ScheduledEffect | null {
  if (!scheduled) return null;
  const id = scheduled.id;
  const main = (type: string) => scheduled.sessionType === type;
  switch (m.type) {
    case 'startCardio':
      return main('conditioning') ? { scheduledId: id, status: 'inProgress' } : null;
    case 'startStrength':
      return main('strength') ? { scheduledId: id, status: 'inProgress' } : null;
    case 'finishCardio':
      return main('conditioning') ? { scheduledId: id, status: 'completed' } : null;
    case 'finishStrength':
      return before && main('strength')
        ? { scheduledId: id, status: finishedStatus(before) === 'completed' ? 'completed' : 'partial' }
        : null;
    case 'discard':
      return before && main(before.session.sessionType) && scheduled.status === 'inProgress'
        ? { scheduledId: id, status: 'scheduled' }
        : null;
    case 'logMobility':
      return main('mobility') ? { scheduledId: id, status: 'completed' } : null;
    case 'logSoccer':
      return main('soccer') ? { scheduledId: id, status: 'completed' } : null;
    case 'skipScheduled':
      return scheduled.status === 'scheduled' ? { scheduledId: id, status: 'skipped' } : null;
    case 'restoreScheduled':
      return scheduled.status === 'skipped' ? { scheduledId: id, status: 'scheduled' } : null;
    case 'moveScheduled':
      return scheduled.status === 'scheduled' ? { scheduledId: id, scheduledDate: m.date } : null;
    default:
      return null;
  }
}

/** [s] with [effect] applied. */
export function withEffect<T extends { status: ScheduledStatus; scheduledDate: LocalDate }>(s: T, effect: ScheduledEffect): T {
  return {
    ...s,
    ...(effect.status ? { status: effect.status } : {}),
    ...(effect.scheduledDate ? { scheduledDate: effect.scheduledDate } : {}),
  };
}
