import type { LiveSessionDto, SessionMutation, SessionPlan, WorkoutSetDto } from '@forge/domain';
import { describe, expect, it } from 'vitest';
import { applyLocal, cleanNote, type ResolvedExercise, cardioStartState, finishedStatus, scheduledEffect, strengthStartState, withEffect } from '../src/offline/liveReducer.ts';

const T0 = '2026-12-14T10:00:00.000Z';
const at = (s: number) => new Date(Date.parse(T0) + s * 1000).toISOString();

function set(n: number, patch: Partial<WorkoutSetDto> = {}): WorkoutSetDto {
  return {
    id: `set-${n}`,
    sessionExerciseId: 'ex-1',
    setNumber: n,
    setType: 'working',
    status: 'planned',
    weight: null,
    unit: 'kg',
    targetReps: 8,
    reps: null,
    durationSeconds: null,
    distanceMeters: null,
    perSide: false,
    restTargetSeconds: 120,
    completedAt: null,
    rir: null,
    notes: null,
    ...patch,
  };
}

function live(): LiveSessionDto {
  return {
    session: {
      id: 's-1',
      scheduledWorkoutId: 'sw-1',
      nameSnapshot: 'Fuerza A',
      sessionType: 'strength',
      weekNumber: 1,
      performedOn: '2026-12-14',
      status: 'inProgress',
      startedAt: T0,
      endedAt: null,
      pausedAt: null,
      pausedTotalSeconds: 0,
      restEndsAt: null,
      restPausedRemainingSeconds: null,
      notes: null,
    },
    exercises: [
      {
        row: {
          id: 'ex-1',
          exerciseId: 'e',
          nameSnapshot: 'Sentadilla',
          loadType: 'barbellTotal',
          isUnilateral: false,
          role: 'primary',
          sortOrder: 0,
          targetSets: 2,
          targetRepsMin: 6,
          targetRepsMax: 8,
          targetRirMin: 2,
          targetRirMax: 3,
          targetRestSeconds: 120,
          notes: null,
          substitutedExerciseId: null,
        },
        sets: [set(1), set(2)],
        lastWeight: null,
        lastUnit: null,
        previous: null,
        isDeloadWeek: false,
      },
    ],
  };
}

const base = { sessionId: 's-1' };
let n = 0;
const m = (x: Record<string, unknown>, seconds = 0) => ({ id: `m-${++n}`, at: at(seconds), ...base, ...x }) as SessionMutation;
const complete = (setId: string | null, seconds = 0) =>
  m({ type: 'completeSet', sessionExerciseId: 'ex-1', setId, newSetId: `extra-${n}`, weight: 100, unit: 'kg', reps: 8, durationSeconds: null, distanceMeters: null }, seconds);

describe('applyLocal', () => {
  it('completes the planned set and starts the prescribed rest', () => {
    const s = applyLocal(live(), complete('set-1', 10));
    expect(s.exercises[0].sets[0]).toMatchObject({ status: 'completed', weight: 100, reps: 8, completedAt: at(10) });
    expect(s.session.restEndsAt).toBe(at(130));
  });

  it('adds an extra set once every planned set is done', () => {
    let s = applyLocal(live(), complete('set-1'));
    s = applyLocal(s, complete('set-2'));
    s = applyLocal(s, complete(null));
    expect(s.exercises[0].sets).toHaveLength(3);
    expect(s.exercises[0].sets[2]).toMatchObject({ setNumber: 3, status: 'completed' });
    // Undoing an extra set removes it; undoing a planned one reopens it.
    s = applyLocal(s, m({ type: 'undoSet', setId: s.exercises[0].sets[2].id }));
    expect(s.exercises[0].sets).toHaveLength(2);
    s = applyLocal(s, m({ type: 'undoSet', setId: 'set-2' }));
    expect(s.exercises[0].sets[1]).toMatchObject({ status: 'planned', weight: null, reps: null });
  });

  it('pauses, adjusts and resumes the rest from the action instant', () => {
    let s = applyLocal(live(), m({ type: 'startRest', seconds: 90 }, 0));
    s = applyLocal(s, m({ type: 'toggleRestPause' }, 30));
    expect(s.session).toMatchObject({ restEndsAt: null, restPausedRemainingSeconds: 60 });
    s = applyLocal(s, m({ type: 'adjustRest', deltaSeconds: 15 }, 40));
    expect(s.session.restPausedRemainingSeconds).toBe(75);
    s = applyLocal(s, m({ type: 'toggleRestPause' }, 100));
    expect(s.session).toMatchObject({ restEndsAt: at(175), restPausedRemainingSeconds: null });
    s = applyLocal(s, m({ type: 'adjustRest', deltaSeconds: -200 }, 110));
    expect(s.session.restEndsAt).toBeNull();
  });

  it('accumulates paused time and closes the session', () => {
    let s = applyLocal(live(), m({ type: 'pause' }, 60));
    s = applyLocal(s, m({ type: 'resume' }, 90));
    expect(s.session).toMatchObject({ status: 'inProgress', pausedTotalSeconds: 30 });
    s = applyLocal(s, complete('set-1', 100));
    s = applyLocal(s, m({ type: 'finishStrength' }, 200));
    expect(s.session).toMatchObject({ status: 'partial', endedAt: at(200), restEndsAt: null });
    expect(s.exercises[0].sets[1].status).toBe('skipped');
    // A closed session ignores further sets.
    expect(applyLocal(s, complete('set-2', 210))).toBe(s);
  });

  it('marks a session completed only when every planned set is done', () => {
    let s = applyLocal(live(), complete('set-1'));
    expect(finishedStatus(s)).toBe('partial');
    s = applyLocal(s, complete('set-2'));
    expect(finishedStatus(s)).toBe('completed');
  });
});

describe('rir and notes', () => {
  it('stores the optional RIR of a completed set and clears it on undo', () => {
    let s = applyLocal(live(), { ...complete('set-1'), rir: 2 } as SessionMutation);
    expect(s.exercises[0].sets[0].rir).toBe(2);
    s = applyLocal(s, complete('set-2'));
    expect(s.exercises[0].sets[1].rir).toBeNull();
    s = applyLocal(s, { ...complete(null), rir: 0 } as SessionMutation);
    expect(s.exercises[0].sets[2].rir).toBe(0);
    s = applyLocal(s, m({ type: 'undoSet', setId: 'set-1' }));
    expect(s.exercises[0].sets[0]).toMatchObject({ status: 'planned', rir: null });
  });

  it('sets, trims, truncates and clears a set note, also on a finished session', () => {
    let s = applyLocal(live(), m({ type: 'setNote', setId: 'set-1', notes: '  molestia en rodilla ' }));
    expect(s.exercises[0].sets[0].notes).toBe('molestia en rodilla');
    expect(s.exercises[0].sets[1].notes).toBeNull();
    s = applyLocal(s, m({ type: 'finishStrength' }, 50));
    s = applyLocal(s, m({ type: 'setNote', setId: 'set-1', notes: 'x'.repeat(600) }));
    expect(s.exercises[0].sets[0].notes).toHaveLength(500);
    s = applyLocal(s, m({ type: 'setNote', setId: 'set-1', notes: '   ' }));
    expect(s.exercises[0].sets[0].notes).toBeNull();
    // Unknown set: unchanged.
    expect(applyLocal(s, m({ type: 'setNote', setId: 'nope', notes: 'a' }))).toBe(s);
  });

  it('sets and clears the session note, also on a finished session', () => {
    let s = applyLocal(live(), m({ type: 'sessionNote', notes: 'agarre cerrado' }));
    expect(s.session.notes).toBe('agarre cerrado');
    s = applyLocal(s, m({ type: 'discard' }, 5));
    s = applyLocal(s, m({ type: 'sessionNote', notes: 'y'.repeat(2500) }));
    expect(s.session.notes).toHaveLength(2000);
    expect(applyLocal(s, m({ type: 'sessionNote', notes: null })).session.notes).toBeNull();
  });

  it('cleanNote counts characters, not UTF-16 units', () => {
    expect(Array.from(cleanNote('💪'.repeat(600), 500)!)).toHaveLength(500);
  });
});

describe('substituteExercise', () => {
  const press: ResolvedExercise = { id: 'e-press', name: 'Press en máquina', loadType: 'machine', isUnilateral: true };
  const original: ResolvedExercise = { id: 'e', name: 'Sentadilla', loadType: 'barbellTotal', isUnilateral: false };
  const sub = (exerciseId: string, seconds = 0) => m({ type: 'substituteExercise', sessionExerciseId: 'ex-1', exerciseId }, seconds);

  it('swaps the exercise, keeps the planned sets and remembers the original', () => {
    const start = live();
    start.exercises[0].lastWeight = 100;
    start.exercises[0].lastUnit = 'kg';
    const s = applyLocal(start, sub('e-press'), press);
    expect(s.exercises[0].row).toMatchObject({
      exerciseId: 'e-press',
      nameSnapshot: 'Press en máquina',
      loadType: 'machine',
      isUnilateral: true,
      substitutedExerciseId: 'e',
      targetSets: 2,
      id: 'ex-1',
    });
    expect(s.exercises[0].sets).toHaveLength(2);
    expect(s.exercises[0]).toMatchObject({ lastWeight: null, lastUnit: null, previous: null });
  });

  it('choosing another exercise keeps the first original; choosing the original undoes it', () => {
    const other: ResolvedExercise = { id: 'e-3', name: 'Prensa', loadType: 'machine', isUnilateral: false };
    let s = applyLocal(live(), sub('e-press'), press);
    s = applyLocal(s, sub('e-3'), other);
    expect(s.exercises[0].row).toMatchObject({ exerciseId: 'e-3', substitutedExerciseId: 'e' });
    s = applyLocal(s, sub('e'), original);
    expect(s.exercises[0].row).toMatchObject({ exerciseId: 'e', nameSnapshot: 'Sentadilla', substitutedExerciseId: null, loadType: 'barbellTotal' });
  });

  it('is refused once a set is completed, on closed sessions, or without resolved data', () => {
    const done = applyLocal(live(), complete('set-1'));
    expect(applyLocal(done, sub('e-press'), press)).toBe(done);
    const closed = applyLocal(live(), m({ type: 'finishStrength' }));
    expect(applyLocal(closed, sub('e-press'), press)).toBe(closed);
    const fresh = live();
    expect(applyLocal(fresh, sub('e-press'))).toBe(fresh);
    expect(applyLocal(fresh, sub('e-press'), original)).toBe(fresh);
    expect(applyLocal(fresh, sub('e'), original)).toBe(fresh);
  });

  it('is allowed again after undoing the only completed set', () => {
    let s = applyLocal(live(), complete('set-1'));
    s = applyLocal(s, m({ type: 'undoSet', setId: 'set-1' }));
    expect(applyLocal(s, sub('e-press'), press).exercises[0].row.exerciseId).toBe('e-press');
  });
});

describe('scheduledEffect', () => {
  const scheduled = { id: 'sw-1', sessionType: 'strength', status: 'inProgress' as const };

  it('moves the day to completed or partial when strength finishes', () => {
    const done = applyLocal(applyLocal(live(), complete('set-1')), complete('set-2'));
    expect(scheduledEffect(done, m({ type: 'finishStrength' }), scheduled)).toEqual({ scheduledId: 'sw-1', status: 'completed' });
    expect(scheduledEffect(live(), m({ type: 'finishStrength' }), scheduled)).toEqual({ scheduledId: 'sw-1', status: 'partial' });
  });

  it('returns the day to pending when its main session is discarded', () => {
    expect(scheduledEffect(live(), m({ type: 'discard' }), scheduled)).toEqual({ scheduledId: 'sw-1', status: 'scheduled' });
  });

  it('only lets cardio move a conditioning day', () => {
    const start = m({ type: 'startCardio', scheduledId: 'sw-1', name: 'Cardio', performedOn: '2026-12-14' });
    expect(scheduledEffect(null, start, scheduled)).toBeNull();
    expect(scheduledEffect(null, start, { ...scheduled, sessionType: 'conditioning' })).toEqual({ scheduledId: 'sw-1', status: 'inProgress' });
  });
});

describe('cardioStartState', () => {
  it('opens a running clock with the client id and instant', () => {
    const start = m({ type: 'startCardio', scheduledId: 'sw-2', name: 'Caminata', performedOn: '2026-12-14' }, 5);
    const s = cardioStartState(start as Extract<SessionMutation, { type: 'startCardio' }>, 3);
    expect(s.session).toMatchObject({ id: 's-1', status: 'inProgress', startedAt: at(5), sessionType: 'conditioning', weekNumber: 3 });
    const finished = applyLocal(s, m({ type: 'finishCardio', modality: 'walk', distanceMeters: null, rpe: 5 }, 65));
    expect(finished.session).toMatchObject({ status: 'completed', endedAt: at(65) });
  });
});

describe('calendar and activity effects', () => {
  const pending = { id: 'sw-1', sessionType: 'mobility', status: 'scheduled' as const };

  it('skips, restores and moves only pending days', () => {
    expect(scheduledEffect(null, m({ type: 'skipScheduled', scheduledId: 'sw-1' }), pending)).toEqual({ scheduledId: 'sw-1', status: 'skipped' });
    expect(scheduledEffect(null, m({ type: 'restoreScheduled', scheduledId: 'sw-1' }), { ...pending, status: 'skipped' })).toEqual({
      scheduledId: 'sw-1',
      status: 'scheduled',
    });
    const move = m({ type: 'moveScheduled', scheduledId: 'sw-1', date: '2026-12-16' });
    expect(scheduledEffect(null, move, pending)).toEqual({ scheduledId: 'sw-1', scheduledDate: '2026-12-16' });
    expect(scheduledEffect(null, move, { ...pending, status: 'completed' })).toBeNull();
  });

  it('completes a mobility day when it is logged', () => {
    const log = m({ type: 'logMobility', scheduledId: 'sw-1', performedOn: '2026-12-14', durationSeconds: 900, completed: [], notes: null });
    expect(scheduledEffect(null, log, pending)).toEqual({ scheduledId: 'sw-1', status: 'completed' });
    expect(scheduledEffect(null, log, { ...pending, sessionType: 'strength' })).toBeNull();
  });

  it('applies status and date patches', () => {
    const s = { id: 'sw-1', status: 'scheduled' as const, scheduledDate: '2026-12-14' };
    expect(withEffect(s, { scheduledId: 'sw-1', scheduledDate: '2026-12-15' })).toEqual({ ...s, scheduledDate: '2026-12-15' });
    expect(withEffect(s, { scheduledId: 'sw-1', status: 'skipped' })).toEqual({ ...s, status: 'skipped' });
  });
});

describe('strengthStartState', () => {
  const prescription = { sets: 2, optionalExtraSets: 0, repsMin: 6, repsMax: 8, rirMin: 2, rirMax: 3, restSeconds: 120, durationSeconds: null, distanceMeters: null, perSide: false, notes: [] };
  const plan: SessionPlan = {
    name: 'Fuerza A',
    focus: null,
    type: 'strength',
    weekNumber: 1,
    week: null,
    exercises: [
      { templateExerciseId: 't1', exerciseId: 'e1', name: 'Sentadilla', isMobility: false, role: 'primary', prescription, loadType: 'barbellTotal', notes: null },
      { templateExerciseId: 't2', exerciseId: 'm1', name: 'Tobillo', isMobility: true, role: 'accessory', prescription, loadType: null, notes: null },
    ],
    cardio: [],
    estimatedMinutes: 30,
    notes: null,
  };

  it('builds the planned sets offline with the queued ids', () => {
    const start = m(
      { type: 'startStrength', scheduledId: 'sw-1', performedOn: '2026-12-14', exerciseIds: ['x1'], setIds: [['a', 'b']] },
      3,
    ) as Extract<SessionMutation, { type: 'startStrength' }>;
    const s = strengthStartState(start, plan, { nameSnapshot: 'Lower Body A', weekNumber: 1 }, 'lb');
    expect(s.session).toMatchObject({ id: 's-1', sessionType: 'strength', status: 'inProgress', startedAt: at(3) });
    expect(s.exercises).toHaveLength(1);
    expect(s.exercises[0].row).toMatchObject({ id: 'x1', targetSets: 2, targetRestSeconds: 120, substitutedExerciseId: null });
    expect(s.session.notes).toBeNull();
    expect(s.exercises[0]).toMatchObject({ previous: null, isDeloadWeek: false });
    expect(s.exercises[0].sets[0]).toMatchObject({ rir: null, notes: null });
    expect(s.exercises[0].sets.map((x) => [x.id, x.unit, x.targetReps])).toEqual([
      ['a', 'lb', 8],
      ['b', 'lb', 8],
    ]);
    // Sets logged offline land on those rows.
    const after = applyLocal(s, { ...complete('a'), sessionExerciseId: 'x1' } as SessionMutation);
    expect(after.exercises[0].sets[0].status).toBe('completed');
  });
});
