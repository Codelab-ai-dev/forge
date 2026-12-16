import type {
  ActiveProgramResponse,
  ActivityLoggedDto,
  LiveSessionDto,
  MutationResponse,
  ProgramDto,
  ScheduledWorkoutDto,
  SessionPlan,
  StartProgramResponse,
} from '@forge/domain';
import { beforeEach, expect, test } from 'vitest';
import { Client, newId, sql } from './helpers.ts';

let c: Client;

beforeEach(async () => {
  c = new Client();
  await c.onboard('2026-10-19'); // a Monday
});

async function active() {
  return (await c.get<ActiveProgramResponse | null>('/api/programs/active')).body;
}

async function scheduled(name: string, week = 1): Promise<ScheduledWorkoutDto> {
  return (await active())!.schedule.find((s) => s.nameSnapshot === name && s.weekNumber === week)!;
}

// ── Calendar ────────────────────────────────────────────────────────────────

test('a pending session moves within the program and keeps its original date', async () => {
  const s = await scheduled('Upper Body A');
  const r = await c.mutate({ type: 'moveScheduled', sessionId: s.id, scheduledId: s.id, date: '2026-10-21' });
  expect(r.status).toBe(200);
  expect((r.body as MutationResponse).scheduled).toMatchObject({ scheduledDate: '2026-10-21', originalDate: '2026-10-20' });

  const outside = await c.mutate({ type: 'moveScheduled', sessionId: s.id, scheduledId: s.id, date: '2027-06-01' });
  expect(outside.status).toBe(422);
});

test('skipping and restoring a pending session', async () => {
  const s = await scheduled('Movilidad y recuperación');
  expect((await c.mutate({ type: 'skipScheduled', sessionId: s.id, scheduledId: s.id })).status).toBe(200);
  expect((await scheduled('Movilidad y recuperación')).status).toBe('skipped');
  // A skipped session cannot move or be skipped again until restored.
  expect((await c.mutate({ type: 'skipScheduled', sessionId: s.id, scheduledId: s.id })).status).toBe(409);
  expect((await c.mutate({ type: 'moveScheduled', sessionId: s.id, scheduledId: s.id, date: '2026-10-22' })).status).toBe(409);
  expect((await c.mutate({ type: 'restoreScheduled', sessionId: s.id, scheduledId: s.id })).status).toBe(200);
  expect((await scheduled('Movilidad y recuperación')).status).toBe('scheduled');
});

// ── Activity logs ───────────────────────────────────────────────────────────

test('logging mobility records each exercise and completes the day', async () => {
  const s = await scheduled('Movilidad y recuperación');
  const plan = (await c.get<SessionPlan>(`/api/scheduled/${s.id}/plan`)).body;
  const done = plan.exercises.slice(0, 2).map((e) => e.templateExerciseId);
  const recordId = newId();
  const r = await c.mutate({
    type: 'logMobility',
    sessionId: recordId,
    scheduledId: s.id,
    performedOn: s.scheduledDate,
    durationSeconds: 1200,
    completed: done,
    notes: 'Cadera rígida',
  });
  expect(r.status).toBe(200);
  expect((r.body as MutationResponse).scheduled!.status).toBe('completed');

  const entries = await sql`select * from mobility_session_entries where mobility_session_id = ${recordId}`;
  expect(entries).toHaveLength(plan.exercises.length);
  expect(entries.filter((e) => e.completed)).toHaveLength(2);

  const logged = (await c.get<ActivityLoggedDto[]>(`/api/scheduled/${s.id}/activity`)).body;
  expect(logged).toEqual([expect.objectContaining({ id: recordId, kind: 'mobility', durationSeconds: 1200 })]);

  // Replaying the same record id with a new mutation id is refused, not retried.
  const again = await c.mutate({
    type: 'logMobility',
    sessionId: recordId,
    scheduledId: s.id,
    performedOn: s.scheduledDate,
    durationSeconds: 600,
    completed: [],
    notes: null,
  });
  expect(again.status).toBe(409);
});

test('soccer logs are kept but only move a soccer day', async () => {
  const s = await scheduled('Movilidad y recuperación');
  const r = await c.mutate({
    type: 'logSoccer',
    sessionId: newId(),
    scheduledId: s.id,
    performedOn: s.scheduledDate,
    kind: 'teamTraining',
    durationSeconds: 5400,
    rpe: 7,
    notes: null,
  });
  expect(r.status).toBe(200);
  expect((r.body as MutationResponse).scheduled!.status).toBe('scheduled');
  const logged = (await c.get<ActivityLoggedDto[]>(`/api/scheduled/${s.id}/activity`)).body;
  expect(logged[0]).toMatchObject({ kind: 'soccer', soccerKind: 'teamTraining', sessionRpe: 7 });
});

// ── Offline strength start ──────────────────────────────────────────────────

test('a strength session started offline keeps the client ids', async () => {
  const s = await scheduled('Lower Body A');
  const plan = (await c.get<SessionPlan>(`/api/scheduled/${s.id}/plan`)).body;
  const strength = plan.exercises.filter((e) => !e.isMobility);
  const sessionId = newId();
  const exerciseIds = strength.map(() => newId());
  const setIds = strength.map((e) => Array.from({ length: e.prescription.sets }, () => newId()));

  const r = await c.mutate({ type: 'startStrength', sessionId, scheduledId: s.id, performedOn: s.scheduledDate, exerciseIds, setIds });
  expect(r.status).toBe(200);
  expect((r.body as MutationResponse).session).toMatchObject({ id: sessionId, status: 'inProgress' });

  const live = (await c.get<LiveSessionDto>(`/api/sessions/${sessionId}/live`)).body;
  expect(live.exercises.map((e) => e.row.id)).toEqual(exerciseIds);
  expect(live.exercises[0].sets.map((x) => x.id)).toEqual(setIds[0]);

  // Sets queued after the start use those ids.
  const done = await c.mutate({
    type: 'completeSet',
    sessionId,
    sessionExerciseId: exerciseIds[0],
    setId: setIds[0][0],
    newSetId: newId(),
    weight: 100,
    unit: 'lb',
    reps: 10,
    durationSeconds: null,
    distanceMeters: null,
  });
  expect(done.status).toBe(200);
  expect((await scheduled('Lower Body A')).status).toBe('inProgress');

  // A second start for the same day returns the open session.
  const other = await c.mutate({ type: 'startStrength', sessionId: newId(), scheduledId: s.id, performedOn: s.scheduledDate, exerciseIds: [], setIds: [] });
  expect((other.body as MutationResponse).session!.id).toBe(sessionId);
});

// ── Programs ────────────────────────────────────────────────────────────────

test('starting a program with history opens a new cycle; pausing hides it', async () => {
  const program = (await active())!.program;
  // Nothing recorded yet: the same cycle moves to the new date.
  let r = await c.post<StartProgramResponse>(`/api/programs/${program.id}/start`, { start: '2026-11-02' });
  expect(r.body).toMatchObject({ restarted: false, program: { cycle: 1, startDate: '2026-11-02' } });

  const s = await scheduled('Upper Body A');
  await c.mutate({ type: 'skipScheduled', sessionId: s.id, scheduledId: s.id });
  r = await c.post<StartProgramResponse>(`/api/programs/${program.id}/start`, { start: '2026-11-09' });
  expect(r.body).toMatchObject({ restarted: true, program: { cycle: 2, status: 'active' } });
  const fresh = (await active())!;
  expect(fresh.schedule.every((x) => x.cycle === 2 && x.status === 'scheduled')).toBe(true);
  expect(fresh.schedule[0].scheduledDate).toBe('2026-11-09');

  const paused = await c.post<ProgramDto>(`/api/programs/${program.id}/pause`);
  expect(paused.body.status).toBe('paused');
  expect(await active()).toBeNull();
});

test('importing a built-in program activates it and pauses the previous one', async () => {
  const before = (await active())!.program;
  const r = await c.post<StartProgramResponse>('/api/programs/import', { blueprintKey: 'athletic_prep_16w', start: '2026-12-07' });
  expect(r.status).toBe(200);
  expect(r.body.program).toMatchObject({ status: 'active', startDate: '2026-12-07' });
  const list = (await c.get<ProgramDto[]>('/api/programs')).body;
  expect(list.find((p) => p.id === before.id)!.status).toBe('paused');
  expect((await c.post('/api/programs/import', { blueprintKey: 'nope', start: '2026-12-07' })).status).toBe(400);
});
