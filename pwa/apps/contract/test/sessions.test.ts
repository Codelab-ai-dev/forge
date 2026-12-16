import type { ActiveProgramResponse, CardioLoggedDto, MutationResponse, ScheduledWorkoutDto } from '@forge/domain';
import { beforeEach, expect, test } from 'vitest';
import { Client, newId, sql } from './helpers.ts';

let c: Client;

beforeEach(async () => {
  c = new Client();
  await c.onboard('2026-10-19'); // a Monday
});

async function scheduled(name: string, week = 1): Promise<ScheduledWorkoutDto> {
  const { body } = await c.get<ActiveProgramResponse>('/api/programs/active');
  return body.schedule.find((s) => s.nameSnapshot === name && s.weekNumber === week)!;
}

async function start(name: string, week = 1): Promise<string> {
  const s = await scheduled(name, week);
  const r = await c.post<{ id: string }>('/api/sessions/strength', {
    scheduledId: s.id,
    at: new Date().toISOString(),
    performedOn: s.scheduledDate,
  });
  expect(r.status).toBe(201);
  return r.body.id;
}

const completeSet = (sessionId: string, sessionExerciseId: string, v: { weight?: number; unit?: 'kg' | 'lb'; reps?: number }, at?: string) =>
  c.mutate({
    type: 'completeSet',
    sessionId,
    sessionExerciseId,
    setId: null,
    newSetId: newId(),
    weight: v.weight ?? null,
    unit: v.unit ?? null,
    reps: v.reps ?? null,
    durationSeconds: null,
    distanceMeters: null,
    ...(at ? { at } : {}),
  });

test('starting snapshots week 1 targets as planned sets and is idempotent', async () => {
  const id = await start('Lower Body A');
  expect(await start('Lower Body A')).toBe(id);

  const live = await c.live(id);
  expect(live.exercises).toHaveLength(6);
  const squat = live.exercises[0];
  expect(squat.row.nameSnapshot).toBe('Sentadilla con barra');
  expect(squat.sets.map((s) => s.status)).toEqual(['planned', 'planned']);
  expect(squat.sets[0].targetReps).toBe(12);
  expect(squat.row.targetRestSeconds).toBe(150);
  expect((await scheduled('Lower Body A')).status).toBe('inProgress');
});

test('logging a set completes it and starts the prescribed rest from the client instant', async () => {
  const id = await start('Lower Body A');
  const squat = (await c.live(id)).exercises[0];
  const at = new Date();
  const r = await completeSet(id, squat.row.id, { weight: 60, reps: 12 }, at.toISOString());
  expect(r.status).toBe(200);
  expect(Date.parse((r.body as MutationResponse).session!.restEndsAt!)).toBe(at.getTime() + 150_000);

  const live = await c.live(id);
  expect(live.exercises[0].sets[0]).toMatchObject({ status: 'completed', weight: 60, reps: 12 });

  // Pause freezes the remainder; resuming sets a new end instant.
  await c.mutate({ type: 'toggleRestPause', sessionId: id });
  let s = (await c.live(id)).session;
  expect(s.restEndsAt).toBeNull();
  expect(s.restPausedRemainingSeconds).toBeGreaterThanOrEqual(148);
  await c.mutate({ type: 'toggleRestPause', sessionId: id });
  expect((await c.live(id)).session.restEndsAt).not.toBeNull();

  await c.mutate({ type: 'adjustRest', sessionId: id, deltaSeconds: -15 });
  await c.mutate({ type: 'clearRest', sessionId: id });
  s = (await c.live(id)).session;
  expect(s.restEndsAt).toBeNull();
  expect(s.restPausedRemainingSeconds).toBeNull();
});

test('replaying a mutation id does not apply it twice', async () => {
  const id = await start('Lower Body A');
  const squat = (await c.live(id)).exercises[0];
  const m = {
    id: newId(),
    at: new Date().toISOString(),
    type: 'completeSet',
    sessionId: id,
    sessionExerciseId: squat.row.id,
    setId: squat.sets[0].id,
    newSetId: newId(),
    weight: 60,
    unit: 'kg',
    reps: 10,
    durationSeconds: null,
    distanceMeters: null,
  };
  expect((await c.post('/api/mutations', m)).status).toBe(200);
  expect((await c.post('/api/mutations', m)).status).toBe(200);
  const sets = (await c.live(id)).exercises[0].sets;
  expect(sets.filter((s) => s.status === 'completed')).toHaveLength(1);
});

test('extra sets use the client id and are removed on undo', async () => {
  const id = await start('Lower Body A');
  const squat = (await c.live(id)).exercises[0];
  for (let i = 0; i < 3; i++) await completeSet(id, squat.row.id, { weight: 60, reps: 10 });
  let sets = (await c.live(id)).exercises[0].sets;
  expect(sets.map((s) => s.setNumber)).toEqual([1, 2, 3]);
  expect(sets.every((s) => s.status === 'completed')).toBe(true);

  await c.mutate({ type: 'undoSet', sessionId: id, setId: sets[2].id });
  await c.mutate({ type: 'undoSet', sessionId: id, setId: sets[0].id });
  sets = (await c.live(id)).exercises[0].sets;
  expect(sets).toHaveLength(2);
  expect(sets[0]).toMatchObject({ status: 'planned', weight: null });
});

test('finishing with pending sets is partial; all sets done is completed', async () => {
  const id = await start('Lower Body A');
  await completeSet(id, (await c.live(id)).exercises[0].row.id, { weight: 60, reps: 12 });
  const r = await c.mutate({ type: 'finishStrength', sessionId: id });
  expect((r.body as MutationResponse).finishedStatus).toBe('partial');
  expect((await scheduled('Lower Body A')).status).toBe('partial');

  const id2 = await start('Upper Body B');
  for (const e of (await c.live(id2)).exercises) for (const _ of e.sets) await completeSet(id2, e.row.id, { reps: 10 });
  const r2 = await c.mutate({ type: 'finishStrength', sessionId: id2 });
  expect((r2.body as MutationResponse).finishedStatus).toBe('completed');
  expect((await scheduled('Upper Body B')).status).toBe('completed');

  // A closed session refuses further sets.
  const late = await completeSet(id2, (await c.live(id2)).exercises[0].row.id, { reps: 5 });
  expect(late.status).toBe(409);
});

test('last weight and unit are suggested in the next session', async () => {
  const id = await start('Lower Body A');
  const squat = (await c.live(id)).exercises[0];
  expect(squat.sets[0].unit).toBe('kg');
  await completeSet(id, squat.row.id, { weight: 135, unit: 'lb', reps: 12 });
  await c.mutate({ type: 'finishStrength', sessionId: id });

  const next = (await c.live(await start('Lower Body A', 2))).exercises[0];
  expect(next.lastWeight).toBe(135);
  expect(next.lastUnit).toBe('lb');
});

test('cardio clock excludes pauses and completes a conditioning day', async () => {
  const saturday = await scheduled('Acondicionamiento / fútbol');
  const sessionId = newId();
  const startedAt = new Date(Date.now() - 20 * 60_000);
  await c.mutate({
    type: 'startCardio',
    sessionId,
    scheduledId: saturday.id,
    name: 'Caminata',
    performedOn: saturday.scheduledDate,
    at: startedAt.toISOString(),
  });
  await sql`update workout_sessions set paused_total_seconds = 120 where id = ${sessionId}`;
  await c.mutate({ type: 'pause', sessionId });
  await c.mutate({ type: 'resume', sessionId });
  await c.mutate({ type: 'finishCardio', sessionId, modality: 'walk', distanceMeters: 1800, rpe: 4 });

  const [cardio] = await sql`select * from cardio_sessions where scheduled_workout_id = ${saturday.id}`;
  expect(cardio.duration_seconds).toBeGreaterThanOrEqual(1078);
  expect(cardio.duration_seconds).toBeLessThanOrEqual(1081);
  expect(cardio).toMatchObject({ modality: 'walk', distance_meters: 1800, workout_session_id: null });
  expect((await scheduled('Acondicionamiento / fútbol')).status).toBe('completed');
  const logged = (await c.get<CardioLoggedDto[]>(`/api/scheduled/${saturday.id}/cardio`)).body;
  expect(logged).toHaveLength(1);
});

test('cardio on a strength day links to it without completing the day', async () => {
  const upperA = await scheduled('Upper Body A');
  const strength = await start('Upper Body A');
  const sessionId = newId();
  await c.mutate({
    type: 'startCardio',
    sessionId,
    scheduledId: upperA.id,
    name: 'Cardio',
    performedOn: upperA.scheduledDate,
    at: new Date(Date.now() - 15 * 60_000).toISOString(),
  });
  await c.mutate({ type: 'finishCardio', sessionId, modality: 'bike', distanceMeters: null, rpe: null });
  const [row] = await sql`select * from cardio_sessions where scheduled_workout_id = ${upperA.id}`;
  expect(row.workout_session_id).toBe(strength);
  expect((await scheduled('Upper Body A')).status).toBe('inProgress');
});

test('discarding returns the day to pending', async () => {
  const lowerA = await scheduled('Lower Body A');
  const id = await start('Lower Body A');
  await c.mutate({ type: 'discard', sessionId: id });
  expect((await scheduled('Lower Body A')).status).toBe('scheduled');
  expect((await c.get(`/api/scheduled/${lowerA.id}/open/strength`)).body).toBeNull();
});
