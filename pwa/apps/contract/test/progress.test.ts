import type {
  ExerciseProgressDto,
  ExerciseProgressSummaryDto,
  HistorySessionDto,
  WeeklyProgressDto,
} from '@forge/domain';
import { beforeEach, expect, test } from 'vitest';
import { addDays, Client, logSet, mondayOf, newId, scheduledByName, sql, startStrength, utcDay } from './helpers.ts';

let c: Client;

beforeEach(async () => {
  c = new Client();
  await c.onboard('2026-10-19');
});

/** Starts Lower Body A of [week] on [on], logs the sets of its first exercise and finishes. */
async function squatSession(week: number, on: string, sets: [number | null, number, ...unknown[]][], finish = true) {
  const id = await startStrength(c, 'Lower Body A', week, on);
  const squat = (await c.live(id)).exercises[0];
  for (const [weight, reps] of sets) await logSet(c, id, squat.row.id, { weight, unit: 'kg', reps });
  if (finish) await c.mutate({ type: 'finishStrength', sessionId: id });
  return { id, squat: squat.row };
}

test('exercise progress on a known dataset', async () => {
  const a = await squatSession(1, '2026-11-02', [[100, 5], [100, 3], [80, 10]]);
  const b = await squatSession(2, '2026-11-09', [[110, 5]]);
  // A cancelled session and an unfinished one do not feed progress.
  const cancelled = await squatSession(3, '2026-11-12', [[200, 5]], false);
  await c.mutate({ type: 'discard', sessionId: cancelled.id });

  const exerciseId = a.squat.exerciseId;
  const list = (await c.get<ExerciseProgressSummaryDto[]>('/api/progress/exercises')).body;
  const squat = list.find((x) => x.exerciseId === exerciseId)!;
  expect(squat).toEqual({
    exerciseId,
    name: 'Sentadilla con barra',
    loadType: 'barbellTotal',
    unit: 'kg',
    sessions: 2,
    lastPerformedOn: '2026-11-09',
    maxWeight: 110,
    bestE1rm: 128.3, // 110 × (1 + 5/30)
  });
  expect(list[0].exerciseId).toBe(exerciseId);

  const detail = await c.get<ExerciseProgressDto>(`/api/progress/exercises/${exerciseId}`);
  expect(detail.status).toBe(200);
  expect(detail.body.summary).toEqual(squat);
  expect(detail.body.points).toEqual([
    {
      sessionId: a.id,
      performedOn: '2026-11-02',
      topWeight: 100,
      topReps: 5,
      e1rm: 116.7, // 100 × (1 + 5/30); 80 × 10 gives 106.7
      volume: 1600, // 500 + 300 + 800
      sets: 3,
    },
    { sessionId: b.id, performedOn: '2026-11-09', topWeight: 110, topReps: 5, e1rm: 128.3, volume: 550, sets: 1 },
  ]);
  const rec = (type: string) => detail.body.records.filter((r) => r.type === type);
  expect(rec('maxWeight')).toEqual([{ type: 'maxWeight', value: 110, weight: 110, reps: 5, unit: 'kg', performedOn: '2026-11-09', sessionId: b.id }]);
  expect(rec('estimatedOneRepMax')).toEqual([
    { type: 'estimatedOneRepMax', value: 128.3, weight: 110, reps: 5, unit: 'kg', performedOn: '2026-11-09', sessionId: b.id },
  ]);
  expect(rec('maxRepsAtWeight').map((r) => [r.weight, r.value, r.reps, r.sessionId])).toEqual([
    [110, 5, 5, b.id],
    [100, 5, 5, a.id], // 5 reps beat the 3 at the same load
    [80, 10, 10, a.id],
  ]);
});

test('unloaded work shows up without weights; unknown or foreign exercises are 404', async () => {
  const id = await startStrength(c, 'Lower Body A', 1, '2026-11-02');
  const live = await c.live(id);
  const row = live.exercises[1].row; // another exercise of the day
  await logSet(c, id, row.id, { weight: null, reps: 12 });
  await c.mutate({ type: 'finishStrength', sessionId: id });
  const summary = (await c.get<ExerciseProgressSummaryDto[]>('/api/progress/exercises')).body.find((x) => x.exerciseId === row.exerciseId)!;
  expect(summary).toMatchObject({ sessions: 1, maxWeight: null, bestE1rm: null, lastPerformedOn: '2026-11-02' });
  const detail = (await c.get<ExerciseProgressDto>(`/api/progress/exercises/${row.exerciseId}`)).body;
  expect(detail.points).toEqual([
    { sessionId: id, performedOn: '2026-11-02', topWeight: null, topReps: null, e1rm: null, volume: 0, sets: 1 },
  ]);
  expect(detail.records).toEqual([]);

  expect((await c.get(`/api/progress/exercises/${newId()}`)).status).toBe(404);
  expect((await c.get('/api/progress/exercises/nope')).status).toBe(400);

  // A visible exercise never done: empty history rather than an error.
  const ex = (await c.get<{ id: string }[]>('/api/library/exercises')).body;
  const unused = ex.find((e) => e.id !== row.exerciseId && e.id !== live.exercises[0].row.exerciseId && !live.exercises.some((l) => l.row.exerciseId === e.id))!;
  const none = await c.get<ExerciseProgressDto>(`/api/progress/exercises/${unused.id}`);
  expect(none.status).toBe(200);
  expect(none.body).toMatchObject({ summary: { sessions: 0, maxWeight: null, bestE1rm: null }, points: [], records: [] });

  // Another user's custom exercise is not visible.
  const other = new Client();
  await other.onboard();
  const [{ id: otherUser }] = await sql`select user_id as id from athletes order by created_at desc limit 1`;
  const customId = newId();
  await sql`insert into exercises (id, owner_user_id, name, category, body_region, load_type, is_custom)
    values (${customId}, ${otherUser}, 'Privado', 'strength', 'upper', 'machine', true)`;
  expect((await other.get(`/api/progress/exercises/${customId}`)).status).toBe(200);
  expect((await c.get(`/api/progress/exercises/${customId}`)).status).toBe(404);
});

test('loads are converted to the athlete unit and rounded to 0.1', async () => {
  // kg athlete, set logged in pounds.
  const a = await squatSession(1, '2026-11-02', [[100, 5]]);
  await sql`update workout_sets set unit = 'lb' where session_exercise_id = ${a.squat.id} and status = 'completed'`;
  const kg = (await c.get<ExerciseProgressDto>(`/api/progress/exercises/${a.squat.exerciseId}`)).body;
  expect(kg.summary).toMatchObject({ unit: 'kg', maxWeight: 45.4, bestE1rm: 52.9 }); // 45.359 × 7/6
  expect(kg.points[0]).toMatchObject({ topWeight: 45.4, e1rm: 52.9, volume: 226.8 });
  expect(kg.records.every((r) => r.unit === 'kg')).toBe(true);

  // lb athlete, set logged in kilograms.
  const lb = new Client();
  await lb.onboard('2026-10-19', { preferredUnit: 'lb' });
  const id = await startStrength(lb, 'Lower Body A', 1, '2026-11-02');
  const squat = (await lb.live(id)).exercises[0];
  expect(squat.sets[0].unit).toBe('lb');
  await logSet(lb, id, squat.row.id, { weight: 50, unit: 'kg', reps: 10 });
  await logSet(lb, id, squat.row.id, { weight: 100, unit: 'lb', reps: 1 });
  await lb.mutate({ type: 'finishStrength', sessionId: id });
  const d = (await lb.get<ExerciseProgressDto>(`/api/progress/exercises/${squat.row.exerciseId}`)).body;
  expect(d.summary).toMatchObject({ unit: 'lb', maxWeight: 110.2, bestE1rm: 147 }); // 110.2311 × (1 + 10/30) = 146.97
  expect(d.points[0]).toMatchObject({ topWeight: 110.2, topReps: 10, volume: 1202.3, sets: 2 }); // 1102.31 + 100
  const list = (await lb.get<ExerciseProgressSummaryDto[]>('/api/progress/exercises')).body;
  expect(list[0]).toMatchObject({ unit: 'lb', maxWeight: 110.2 });
  const hist = (await lb.get<HistorySessionDto[]>('/api/history/sessions')).body;
  expect(hist[0]).toMatchObject({ unit: 'lb', volume: 1202.3, completedSets: 2 });
});

test('e1RM only counts 1-12 reps of exercises that allow it', async () => {
  const a = await squatSession(1, '2026-11-02', [[60, 15], [50, 12]]);
  const d = (await c.get<ExerciseProgressDto>(`/api/progress/exercises/${a.squat.exerciseId}`)).body;
  expect(d.points[0].e1rm).toBe(70); // 50 × (1 + 12/30); the 15-rep set is ignored
  expect(d.summary).toMatchObject({ maxWeight: 60, bestE1rm: 70 });

  const id = await startStrength(c, 'Lower Body A', 2, '2026-11-09');
  const live = await c.live(id);
  const other = live.exercises.find((e) => e.row.exerciseId !== a.squat.exerciseId)!;
  const lib = (await c.get<{ id: string; allowsOneRepMaxEstimate: boolean }[]>('/api/library/exercises')).body;
  const blocked = live.exercises.find((e) => lib.find((x) => x.id === e.row.exerciseId)?.allowsOneRepMaxEstimate === false) ?? other;
  await logSet(c, id, blocked.row.id, { weight: 30, unit: 'kg', reps: 8 });
  const d2 = (await c.get<ExerciseProgressDto>(`/api/progress/exercises/${blocked.row.exerciseId}`)).body;
  const allows = lib.find((x) => x.id === blocked.row.exerciseId)!.allowsOneRepMaxEstimate;
  expect(d2.points[0].e1rm).toBe(allows ? 38 : null);
  expect(d2.records.some((r) => r.type === 'estimatedOneRepMax')).toBe(allows);
});

test('weekly buckets: volume, sets, sessions, cardio and plan adherence', async () => {
  const thisMonday = mondayOf(utcDay());
  const lb = new Client();
  await lb.onboard(thisMonday); // week 1 of the program is the current week
  const lowerA = await scheduledByName(lb, 'Lower Body A', 1);
  const done = async (on: string, sets: [number, number][]) => {
    const id = await startStrength(lb, 'Lower Body A', 1, on);
    const row = (await lb.live(id)).exercises[0].row;
    for (const [w, r] of sets) await logSet(lb, id, row.id, { weight: w, unit: 'kg', reps: r });
    await lb.mutate({ type: 'finishStrength', sessionId: id });
    return id;
  };
  // Two sessions this week, one two weeks ago, one cancelled this week.
  await done(utcDay(), [[100, 5], [100, 5]]);
  await done(thisMonday, [[40, 10]]);
  await done(addDays(thisMonday, -14), [[50, 10], [20, 5]]);
  const cancelled = await startStrength(lb, 'Upper Body A', 1, utcDay());
  await logSet(lb, cancelled, (await lb.live(cancelled)).exercises[0].row.id, { weight: 999, unit: 'kg', reps: 9 });
  await lb.mutate({ type: 'discard', sessionId: cancelled });

  const athlete = (await lb.get<{ athlete: { id: string } }>('/api/auth/me')).body.athlete.id;
  await sql`insert into cardio_sessions (id, athlete_id, modality, performed_on, duration_seconds) values
    (${newId()}, ${athlete}, 'walk', ${addDays(thisMonday, -7)}, 1800), (${newId()}, ${athlete}, 'bike', ${addDays(thisMonday, -6)}, 1230)`;

  const r = await lb.get<WeeklyProgressDto[]>('/api/progress/weekly?weeks=3');
  expect(r.status).toBe(200);
  expect(r.body.map((w) => w.weekStart)).toEqual([addDays(thisMonday, -14), addDays(thisMonday, -7), thisMonday]);
  expect(r.body[0]).toMatchObject({ volume: 600, unit: 'kg', completedSets: 2, strengthSessions: 1, cardioMinutes: 0 }); // 500 + 100
  expect(r.body[1]).toMatchObject({ volume: 0, completedSets: 0, strengthSessions: 0, cardioMinutes: 51, scheduled: 0, done: 0 }); // 30 + 20.5 → 51
  expect(r.body[2]).toMatchObject({ volume: 1400, completedSets: 3, strengthSessions: 2, cardioMinutes: 0 }); // 1000 + 400

  const program = (await lb.get<{ schedule: { scheduledDate: string; sessionType: string; status: string }[] }>('/api/programs/active')).body;
  const inWeek = program.schedule.filter((s) => s.scheduledDate >= thisMonday && s.scheduledDate < addDays(thisMonday, 7) && s.sessionType !== 'rest');
  expect(inWeek.length).toBeGreaterThanOrEqual(4);
  expect(r.body[2].scheduled).toBe(inWeek.length);
  // Lower Body A was finished twice (partial each time) and Upper Body A discarded.
  expect(r.body[2].done).toBe(inWeek.filter((s) => s.status === 'completed' || s.status === 'partial').length);
  expect(r.body[2].done).toBe(1);
  expect(lowerA.weekNumber).toBe(1);
});

test('weekly parameters: default 12 weeks, 1-52 accepted, others refused', async () => {
  const def = (await c.get<WeeklyProgressDto[]>('/api/progress/weekly')).body;
  expect(def).toHaveLength(12);
  expect(def.at(-1)!.weekStart).toBe(mondayOf(utcDay()));
  expect(def.every((w, i) => i === 0 || w.weekStart > def[i - 1].weekStart)).toBe(true);
  expect((await c.get<WeeklyProgressDto[]>('/api/progress/weekly?weeks=1')).body).toHaveLength(1);
  expect((await c.get<WeeklyProgressDto[]>('/api/progress/weekly?weeks=52')).body).toHaveLength(52);
  for (const w of ['0', '53', '-1', 'x', '1.5']) expect((await c.get(`/api/progress/weekly?weeks=${w}`)).status, w).toBe(400);

  // The client's local date decides the current week (Sunday 2026-11-15 → week of Monday 2026-11-09).
  const local = (await c.get<WeeklyProgressDto[]>('/api/progress/weekly?weeks=2&today=2026-11-15')).body;
  expect(local.map((w) => w.weekStart)).toEqual(['2026-11-02', '2026-11-09']);
  expect((await c.get('/api/progress/weekly?today=2026-02-30')).status).toBe(400);
});

test('history lists finished sessions newest first with totals, duration and notes', async () => {
  const a = await squatSession(1, '2026-11-02', [[100, 5], [null, 12]]); // the unloaded set does not count
  const b = await squatSession(2, '2026-11-09', [[60, 10]]);
  const cancelled = await squatSession(3, '2026-11-12', [[70, 5]], false);
  await c.mutate({ type: 'discard', sessionId: cancelled.id });
  await startStrength(c, 'Upper Body A', 1, '2026-11-13'); // still open: not history
  await c.mutate({ type: 'sessionNote', sessionId: b.id, notes: 'se sintió bien' });

  const r = await c.get<HistorySessionDto[]>('/api/history/sessions');
  expect(r.status).toBe(200);
  expect(r.body.map((s) => [s.id, s.status, s.performedOn])).toEqual([
    [cancelled.id, 'cancelled', '2026-11-12'],
    [b.id, 'partial', '2026-11-09'],
    [a.id, 'partial', '2026-11-02'],
  ]);
  expect(r.body[0]).toMatchObject({ nameSnapshot: 'Lower Body A', sessionType: 'strength', completedSets: 1, volume: 350, unit: 'kg', notes: null });
  expect(r.body[1]).toMatchObject({ completedSets: 1, volume: 600, notes: 'se sintió bien' });
  expect(r.body[2]).toMatchObject({ completedSets: 1, volume: 500 });
  for (const s of r.body) {
    expect(s.durationSeconds).toBeGreaterThanOrEqual(0);
    expect(s.durationSeconds).toBeLessThan(60);
  }
  // Active time subtracts pauses.
  await sql`update workout_sessions set started_at = ended_at - interval '1 hour', paused_total_seconds = 600 where id = ${b.id}`;
  expect((await c.get<HistorySessionDto[]>('/api/history/sessions')).body[1].durationSeconds).toBe(3000);
});

test('history pages by performedOn cursor and validates its parameters', async () => {
  for (const [w, on] of [[1, '2026-11-02'], [2, '2026-11-09'], [3, '2026-11-16']] as const) await squatSession(w, on, [[50, 5]]);
  expect((await c.get<HistorySessionDto[]>('/api/history/sessions?limit=2')).body.map((s) => s.performedOn)).toEqual(['2026-11-16', '2026-11-09']);
  expect((await c.get<HistorySessionDto[]>('/api/history/sessions?limit=2&before=2026-11-09')).body.map((s) => s.performedOn)).toEqual(['2026-11-02']);
  expect((await c.get<HistorySessionDto[]>('/api/history/sessions?before=2026-11-02')).body).toEqual([]);
  for (const q of ['limit=0', 'limit=51', 'limit=x', 'before=nope', 'before=2026-02-30']) expect((await c.get(`/api/history/sessions?${q}`)).status, q).toBe(400);
  expect((await c.get<HistorySessionDto[]>('/api/history/sessions?limit=50')).body).toHaveLength(3);
});

test('history cursor with beforeId pages sessions that share a date without gaps', async () => {
  const ids: string[] = [];
  for (const w of [1, 2, 3, 4]) ids.push((await squatSession(w, '2026-11-02', [[50, 5]])).id);
  const older = (await squatSession(5, '2026-10-30', [[50, 5]])).id;
  const expected = [...ids].sort().reverse().concat(older);
  const seen: string[] = [];
  let q = '?limit=1';
  for (let i = 0; i < 10; i++) {
    const page = (await c.get<HistorySessionDto[]>(`/api/history/sessions${q}`)).body;
    if (page.length === 0) break;
    seen.push(page[0].id);
    q = `?limit=1&before=${page[0].performedOn}&beforeId=${page[0].id}`;
  }
  expect(seen).toEqual(expected);
  // Bigger pages too, and the unfiltered order is the same.
  expect((await c.get<HistorySessionDto[]>('/api/history/sessions')).body.map((s) => s.id)).toEqual(expected);
  const rest = await c.get<HistorySessionDto[]>(`/api/history/sessions?limit=2&before=2026-11-02&beforeId=${expected[1]}`);
  expect(rest.body.map((s) => s.id)).toEqual(expected.slice(2, 4));
  // before alone stays exclusive on the date.
  expect((await c.get<HistorySessionDto[]>('/api/history/sessions?before=2026-11-02')).body.map((s) => s.id)).toEqual([older]);
  for (const q2 of [`beforeId=${ids[0]}`, 'before=2026-11-02&beforeId=nope']) expect((await c.get(`/api/history/sessions?${q2}`)).status, q2).toBe(400);
});

test('progress and history only see the own athlete', async () => {
  const a = await squatSession(1, '2026-11-02', [[100, 5]]);
  const other = new Client();
  await other.onboard();
  expect((await other.get<unknown[]>('/api/progress/exercises')).body).toEqual([]);
  expect((await other.get<unknown[]>('/api/history/sessions')).body).toEqual([]);
  const d = (await other.get<ExerciseProgressDto>(`/api/progress/exercises/${a.squat.exerciseId}`)).body;
  expect(d.points).toEqual([]);
  expect((await other.get(`/api/sessions/${a.id}/live`)).status).toBe(404);
  // The finished session's detail view works for its owner.
  const live = await c.get<{ session: { status: string } }>(`/api/sessions/${a.id}/live`);
  expect(live.status).toBe(200);
  expect(live.body.session.status).toBe('partial');
  expect((await new Client().get('/api/progress/weekly')).status).toBe(401);
});
