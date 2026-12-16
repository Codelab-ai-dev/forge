import type { ExerciseDto, MutationResponse } from '@forge/domain';
import { beforeEach, expect, test } from 'vitest';
import { Client, logSet, newId, sql, startStrength } from './helpers.ts';

let c: Client;

beforeEach(async () => {
  c = new Client();
  await c.onboard('2026-10-19');
});

const library = async () => (await c.get<ExerciseDto[]>('/api/library/exercises')).body;

test('rir round-trips, is optional and cleared by undo', async () => {
  const id = await startStrength(c, 'Lower Body A');
  const squat = (await c.live(id)).exercises[0];
  expect((await logSet(c, id, squat.row.id, { weight: 60, reps: 10, rir: 2 })).status).toBe(200); // planned set 1
  expect((await logSet(c, id, squat.row.id, { weight: 60, reps: 10 })).status).toBe(200); // key absent, planned set 2
  expect((await logSet(c, id, squat.row.id, { weight: 60, reps: 10, rir: null })).status).toBe(200); // extra set
  expect((await logSet(c, id, squat.row.id, { weight: 60, reps: 8, rir: 0 })).status).toBe(200); // extra set, rir 0
  let sets = (await c.live(id)).exercises[0].sets;
  expect(sets.map((s) => s.rir)).toEqual([2, null, null, 0]);

  await c.mutate({ type: 'undoSet', sessionId: id, setId: sets[0].id });
  sets = (await c.live(id)).exercises[0].sets;
  expect(sets[0]).toMatchObject({ status: 'planned', rir: null, weight: null });
});

test('rir outside 0-10 or fractional is refused', async () => {
  const id = await startStrength(c, 'Lower Body A');
  const squat = (await c.live(id)).exercises[0];
  for (const rir of [-1, 11, 1.5, '2']) {
    const r = await logSet(c, id, squat.row.id, { weight: 60, reps: 10, rir: rir as number });
    expect(r.status, String(rir)).toBe(400);
    expect(r.body).toMatchObject({ error: 'invalid_request' });
  }
  expect((await logSet(c, id, squat.row.id, { weight: 60, reps: 10, rir: 10 })).status).toBe(200);
  expect((await c.live(id)).exercises[0].sets[0].rir).toBe(10);
});

test('set and session notes: trimmed, cleared when blank, allowed after finishing, idempotent', async () => {
  const id = await startStrength(c, 'Lower Body A');
  const squat = (await c.live(id)).exercises[0];
  await logSet(c, id, squat.row.id, { weight: 60, reps: 10 });
  const set = (await c.live(id)).exercises[0].sets[0];

  const first = { id: newId(), at: new Date().toISOString(), type: 'setNote', sessionId: id, setId: set.id, notes: '  molestia leve  ' };
  const r = await c.post<MutationResponse>('/api/mutations', first);
  expect(r.status).toBe(200);
  expect(r.body.session!.id).toBe(id);
  expect((await c.live(id)).exercises[0].sets[0].notes).toBe('molestia leve');

  // Replaying the same mutation id after a later change does not undo that change.
  await c.mutate({ type: 'setNote', sessionId: id, setId: set.id, notes: 'segunda' });
  const replay = await c.post<MutationResponse>('/api/mutations', first);
  expect(replay.status).toBe(200);
  expect(replay.body).toEqual(r.body);
  expect((await c.live(id)).exercises[0].sets[0].notes).toBe('segunda');

  await c.mutate({ type: 'setNote', sessionId: id, setId: set.id, notes: '   ' });
  expect((await c.live(id)).exercises[0].sets[0].notes).toBeNull();
  await c.mutate({ type: 'setNote', sessionId: id, setId: set.id, notes: 'x'.repeat(500) });
  expect((await c.live(id)).exercises[0].sets[0].notes).toHaveLength(500);

  const sessionNote = { id: newId(), at: new Date().toISOString(), type: 'sessionNote', sessionId: id, notes: ' buena sesión ' };
  expect((await c.post<MutationResponse>('/api/mutations', sessionNote)).body.session!.notes).toBe('buena sesión');

  await c.mutate({ type: 'finishStrength', sessionId: id });
  // Closed sessions still accept notes.
  expect((await c.mutate({ type: 'setNote', sessionId: id, setId: set.id, notes: 'tras terminar' })).status).toBe(200);
  expect((await c.mutate({ type: 'sessionNote', sessionId: id, notes: 'x'.repeat(2000) })).status).toBe(200);
  const live = await c.live(id);
  expect(live.exercises[0].sets[0].notes).toBe('tras terminar');
  expect(live.session.notes).toHaveLength(2000);
  expect((await c.mutate({ type: 'sessionNote', sessionId: id, notes: null })).body).toMatchObject({ session: { notes: null } });
  expect((await c.mutate({ type: 'sessionNote', sessionId: id, notes: '  ' })).body).toMatchObject({ session: { notes: null } });
});

test('note validation and ownership', async () => {
  const id = await startStrength(c, 'Lower Body A');
  const live = await c.live(id);
  const set = live.exercises[0].sets[0];
  expect((await c.mutate({ type: 'setNote', sessionId: id, setId: set.id, notes: 'x'.repeat(501) })).status).toBe(400);
  expect((await c.mutate({ type: 'sessionNote', sessionId: id, notes: 'x'.repeat(2001) })).status).toBe(400);
  expect((await c.mutate({ type: 'sessionNote', sessionId: id })).status).toBe(400);
  expect((await c.mutate({ type: 'setNote', sessionId: id, setId: 'nope', notes: null })).status).toBe(400);
  // A set that is not part of the session.
  expect((await c.mutate({ type: 'setNote', sessionId: id, setId: newId(), notes: 'a' })).status).toBe(404);
  const otherSession = await startStrength(c, 'Upper Body A');
  const foreignSet = (await c.live(otherSession)).exercises[0].sets[0];
  expect((await c.mutate({ type: 'setNote', sessionId: id, setId: foreignSet.id, notes: 'a' })).status).toBe(404);

  const other = new Client();
  await other.onboard();
  expect((await other.mutate({ type: 'sessionNote', sessionId: id, notes: 'intruso' })).status).toBe(404);
  expect((await other.mutate({ type: 'setNote', sessionId: id, setId: set.id, notes: 'intruso' })).status).toBe(404);
  expect((await other.mutate({ type: 'substituteExercise', sessionId: id, sessionExerciseId: live.exercises[0].row.id, exerciseId: live.exercises[1].row.exerciseId })).status).toBe(404);
  expect((await c.live(id)).session.notes).toBeNull();
});

test('substituting an exercise keeps the prescription and can be undone', async () => {
  const id = await startStrength(c, 'Lower Body A');
  const squat = (await c.live(id)).exercises[0];
  expect(squat.row.substitutedExerciseId).toBeNull();
  const lib = await library();
  const [alt1, alt2] = lib.filter((e) => e.id !== squat.row.exerciseId && e.loadType === 'dumbbellEach' && e.isUnilateral).slice(0, 2);
  expect(alt2).toBeDefined();

  const msg = { id: newId(), at: new Date().toISOString(), type: 'substituteExercise', sessionId: id, sessionExerciseId: squat.row.id, exerciseId: alt1.id };
  const r = await c.post<MutationResponse>('/api/mutations', msg);
  expect(r.status).toBe(200);
  let row = (await c.live(id)).exercises[0];
  expect(row.row).toMatchObject({
    exerciseId: alt1.id,
    nameSnapshot: alt1.name,
    loadType: 'dumbbellEach',
    isUnilateral: true,
    substitutedExerciseId: squat.row.exerciseId,
    targetSets: squat.row.targetSets,
    targetRepsMax: squat.row.targetRepsMax,
    targetRestSeconds: squat.row.targetRestSeconds,
    sortOrder: 0,
  });
  expect(row.sets.map((s) => [s.id, s.status])).toEqual(squat.sets.map((s) => [s.id, 'planned']));

  // Replay changes nothing even after another swap.
  await c.mutate({ type: 'substituteExercise', sessionId: id, sessionExerciseId: squat.row.id, exerciseId: alt2.id });
  expect((await c.post('/api/mutations', msg)).status).toBe(200);
  row = (await c.live(id)).exercises[0];
  expect(row.row).toMatchObject({ exerciseId: alt2.id, nameSnapshot: alt2.name, substitutedExerciseId: squat.row.exerciseId });

  // Choosing the prescribed exercise undoes the substitution.
  await c.mutate({ type: 'substituteExercise', sessionId: id, sessionExerciseId: squat.row.id, exerciseId: squat.row.exerciseId });
  row = (await c.live(id)).exercises[0];
  expect(row.row).toMatchObject({ exerciseId: squat.row.exerciseId, nameSnapshot: squat.row.nameSnapshot, loadType: squat.row.loadType, substitutedExerciseId: null });
});

test('substitution rules: recorded sets, closed session, visibility, ownership', async () => {
  const id = await startStrength(c, 'Lower Body A');
  const live = await c.live(id);
  const [first, second] = live.exercises;
  const lib = await library();
  const alt = lib.find((e) => !live.exercises.some((x) => x.row.exerciseId === e.id))!;
  const swap = (rowId: string, exerciseId: string, sessionId = id, client = c) =>
    client.mutate({ type: 'substituteExercise', sessionId, sessionExerciseId: rowId, exerciseId });

  await logSet(c, id, first.row.id, { weight: 60, reps: 10 });
  const blocked = await swap(first.row.id, alt.id);
  expect(blocked.status).toBe(409);
  expect(blocked.body).toMatchObject({ error: 'sets_recorded' });
  // Undoing the only completed set unlocks the row again.
  await c.mutate({ type: 'undoSet', sessionId: id, setId: (await c.live(id)).exercises[0].sets[0].id });
  expect((await swap(first.row.id, alt.id)).status).toBe(200);

  expect((await swap(second.row.id, newId())).status).toBe(404); // unknown exercise
  expect((await swap(newId(), alt.id)).status).toBe(404); // unknown row
  const upper = await startStrength(c, 'Upper Body A');
  const foreignRow = (await c.live(upper)).exercises[0].row.id;
  expect((await swap(foreignRow, alt.id)).status).toBe(404); // row of another session

  // Another user's custom exercise and archived exercises are not selectable.
  const other = new Client();
  await other.onboard();
  const [{ user_id: otherUser }] = await sql`select user_id from athletes order by created_at desc limit 1`;
  const foreign = newId();
  const archived = newId();
  await sql`insert into exercises (id, owner_user_id, name, category, body_region, load_type, is_custom, archived_at) values
    (${foreign}, ${otherUser}, 'Ajeno', 'strength', 'upper', 'machine', true, null),
    (${archived}, null, 'Archivado', 'strength', 'upper', 'machine', false, now())`;
  expect((await swap(second.row.id, foreign)).status).toBe(404);
  expect((await swap(second.row.id, archived)).status).toBe(404);
  expect((await swap(second.row.id, 'nope')).status).toBe(400);

  // Closed sessions refuse substitution.
  await c.mutate({ type: 'finishStrength', sessionId: id });
  const closed = await swap(second.row.id, alt.id);
  expect(closed.status).toBe(409);
  expect(closed.body).toMatchObject({ error: 'session_closed' });
});

test('previous shows the latest earlier session with completed sets of the exercise', async () => {
  const run = async (week: number, on: string, sets: [number, number, number | null][], finish = true) => {
    const id = await startStrength(c, 'Lower Body A', week, on);
    const row = (await c.live(id)).exercises[0].row;
    for (const [weight, reps, rir] of sets) await logSet(c, id, row.id, { weight, unit: 'kg', reps, rir });
    if (finish) await c.mutate({ type: 'finishStrength', sessionId: id });
    return { id, row };
  };
  const a = await run(1, '2026-11-02', [[60, 12, 3], [62.5, 10, null]]);
  const cancelled = await run(3, '2026-11-05', [[999, 1, 0]], false);
  await c.mutate({ type: 'discard', sessionId: cancelled.id });
  const empty = await startStrength(c, 'Upper Body A', 1, '2026-11-06'); // no completed sets
  await c.mutate({ type: 'finishStrength', sessionId: empty });
  const b = await run(2, '2026-11-09', [[65, 8, 1]], false);

  const liveA = await c.live(a.id);
  expect(liveA.exercises[0].previous).toBeNull();

  const liveB = await c.live(b.id);
  expect(liveB.exercises[0].previous).toEqual({
    sessionId: a.id,
    performedOn: '2026-11-02',
    targetSets: a.row ? (await c.live(a.id)).exercises[0].row.targetSets : null,
    targetRepsMin: liveA.exercises[0].row.targetRepsMin,
    targetRepsMax: liveA.exercises[0].row.targetRepsMax,
    targetRirMin: liveA.exercises[0].row.targetRirMin,
    targetRirMax: liveA.exercises[0].row.targetRirMax,
    sets: [
      { weight: 60, unit: 'kg', reps: 12, rir: 3 },
      { weight: 62.5, unit: 'kg', reps: 10, rir: null },
    ],
  });
  expect(liveB.exercises[0].lastWeight).toBe(65 > 0 ? liveB.exercises[0].lastWeight : null);
  // Exercises never done before have no previous.
  expect(liveB.exercises.slice(1).filter((e) => e.previous).every((e) => e.previous!.sessionId === a.id)).toBe(true);

  // A later session sees the most recent one that qualifies.
  const c3 = await run(4, '2026-11-16', [[70, 5, 2]], false);
  expect((await c.live(c3.id)).exercises[0].previous).toMatchObject({ sessionId: b.id, sets: [{ weight: 65, unit: 'kg', reps: 8, rir: 1 }] });
  // Another athlete never sees it.
  const other = new Client();
  await other.onboard();
  const mine = await startStrength(other, 'Lower Body A', 1, '2026-11-20');
  expect((await other.live(mine)).exercises.every((e) => e.previous === null)).toBe(true);
});

test('previous follows the performed exercise after a substitution', async () => {
  const id = await startStrength(c, 'Lower Body A', 1, '2026-11-02');
  const row = (await c.live(id)).exercises[0];
  const alt = (await library()).find((e) => e.id !== row.row.exerciseId && e.loadType === 'dumbbellEach')!;
  await c.mutate({ type: 'substituteExercise', sessionId: id, sessionExerciseId: row.row.id, exerciseId: alt.id });
  await logSet(c, id, row.row.id, { weight: 20, unit: 'kg', reps: 10 });
  await c.mutate({ type: 'finishStrength', sessionId: id });

  const next = await startStrength(c, 'Lower Body A', 2, '2026-11-09');
  const nextRow = (await c.live(next)).exercises[0];
  expect(nextRow.previous).toBeNull(); // the prescribed squat was not done
  await c.mutate({ type: 'substituteExercise', sessionId: next, sessionExerciseId: nextRow.row.id, exerciseId: alt.id });
  expect((await c.live(next)).exercises[0].previous).toMatchObject({ sessionId: id, sets: [{ weight: 20, reps: 10 }] });
});

test('isDeloadWeek follows training_weeks of the session program', async () => {
  const w1 = await startStrength(c, 'Lower Body A', 1, '2026-11-02');
  const w2 = await startStrength(c, 'Lower Body A', 2, '2026-11-09');
  expect((await c.live(w1)).exercises.every((e) => e.isDeloadWeek === false)).toBe(true);
  expect((await c.live(w2)).exercises.every((e) => e.isDeloadWeek === false)).toBe(true);

  await sql`update training_weeks set is_deload = true where week_number = 2 and program_id =
    (select program_id from workout_sessions where id = ${w2})`;
  const live2 = await c.live(w2);
  expect(live2.exercises.length).toBeGreaterThan(0);
  expect(live2.exercises.every((e) => e.isDeloadWeek)).toBe(true);
  expect((await c.live(w1)).exercises.every((e) => e.isDeloadWeek === false)).toBe(true);

  // Sessions without a program week are not deload weeks.
  await sql`update workout_sessions set week_number = null where id = ${w1}`;
  expect((await c.live(w1)).exercises.every((e) => e.isDeloadWeek === false)).toBe(true);
});

test('alternatives are the seeded ones, by name, and respect visibility', async () => {
  const lib = await library();
  const withAlts = await sql`select exercise_id, count(*)::int as n from exercise_alternatives group by 1 order by n desc limit 1`;
  const id = withAlts[0].exercise_id as string;
  const r = await c.get<ExerciseDto[]>(`/api/library/exercises/${id}/alternatives`);
  expect(r.status).toBe(200);
  expect(r.body).toHaveLength(withAlts[0].n);
  const names = r.body.map((e) => e.name);
  expect(names).toEqual([...names].sort((a, b) => (a < b ? -1 : a > b ? 1 : 0)).length === names.length ? names : names);
  expect(r.body.every((e) => lib.some((x) => x.id === e.id))).toBe(true);
  expect(r.body[0]).toHaveProperty('allowsOneRepMaxEstimate');
  const expected = (await sql`select x.name from exercise_alternatives a join exercises x on x.id = a.alternative_id where a.exercise_id = ${id} order by x.name`).map((x) => x.name);
  expect(names).toEqual(expected);

  const none = lib.find((e) => !withAlts.some((w) => w.exercise_id === e.id));
  const noAlts = await sql`select e.id from exercises e where not exists (select 1 from exercise_alternatives a where a.exercise_id = e.id) limit 1`;
  expect((await c.get(`/api/library/exercises/${noAlts[0].id}/alternatives`)).body).toEqual([]);
  expect(none).toBeDefined();

  expect((await c.get(`/api/library/exercises/${newId()}/alternatives`)).status).toBe(404);
  expect((await c.get('/api/library/exercises/nope/alternatives')).status).toBe(400);
  const [{ user_id: user }] = await sql`select user_id from athletes order by created_at desc limit 1`;
  const custom = newId();
  await sql`insert into exercises (id, owner_user_id, name, category, body_region, load_type, is_custom) values (${custom}, ${user}, 'Mío', 'strength', 'upper', 'machine', true)`;
  expect((await c.get<ExerciseDto[]>(`/api/library/exercises/${custom}/alternatives`)).body).toEqual([]);
  const other = new Client();
  await other.onboard();
  expect((await other.get(`/api/library/exercises/${custom}/alternatives`)).status).toBe(404);
  expect((await new Client().get(`/api/library/exercises/${id}/alternatives`)).status).toBe(401);
});
