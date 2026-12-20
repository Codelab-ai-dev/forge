import type {
  AiAnalysisDto,
  AiConfigDto,
  AiProgramRequest,
  ProgramDocument,
  ProgramDto,
} from '@forge/domain';
import { beforeEach, describe, expect, test } from 'vitest';
import { addDays, athleteIdOf, Client, groqCalls, linkCoach, makeCoach, mondayOf, newId, sql, startStrength, utcDay } from './helpers.ts';

const HDR = 'X-Forge-Athlete';
const DAILY_LIMIT = 5; // AI_DAILY_LIMIT in globalSetup

let c: Client;

beforeEach(async () => {
  c = new Client();
  await c.onboard(utcDay(-6));
});

async function consent(client: Client, value = true) {
  const r = await client.post<AiConfigDto>('/api/ai/consent', { consent: value });
  expect(r.status).toBe(200);
  return r.body;
}

const config = async (client: Client) => (await client.get<AiConfigDto>('/api/ai/config')).body;

/** Starts and finishes a strength session performed today (one logged set, so it ends 'partial'). */
async function finishedSession(client: Client, name = 'Lower Body A'): Promise<string> {
  const id = await startStrength(client, name, 1, utcDay());
  const live = await client.live(id);
  const row = live.exercises[0].row.id;
  const r = await client.mutate({
    type: 'completeSet', sessionId: id, sessionExerciseId: row, setId: null, newSetId: newId(),
    weight: 60, unit: 'kg', reps: 10, durationSeconds: null, distanceMeters: null,
  });
  expect(r.status).toBe(200);
  expect((await client.mutate({ type: 'finishStrength', sessionId: id })).status).toBe(200);
  return id;
}

const summary = (client: Client, id: string, locale = 'es') =>
  client.post<AiAnalysisDto>(`/api/ai/sessions/${id}/summary`, { locale });

const thisMonday = () => mondayOf(utcDay());

/** Requests the fake Groq received since [from]. */
const callsSince = (from: number) => groqCalls().slice(from);

describe('config and consent', () => {
  test('config requires a session and reports the caller state', async () => {
    expect((await new Client().get('/api/ai/config')).status).toBe(401);
    expect((await new Client().post('/api/ai/consent', { consent: true })).status).toBe(401);
    expect(await config(c)).toEqual({
      enabled: true, model: 'openai/gpt-oss-120b', consented: false, dailyLimit: DAILY_LIMIT, remaining: DAILY_LIMIT,
    });
  });

  test('consent can be given and withdrawn; the body is validated', async () => {
    expect((await consent(c, true)).consented).toBe(true);
    expect((await config(c)).consented).toBe(true);
    expect((await consent(c, false)).consented).toBe(false);
    expect((await c.post('/api/ai/consent', { consent: 'yes' })).status).toBe(400);
    expect((await c.post('/api/ai/consent', {})).status).toBe(400);
    // Another user is not affected.
    const other = new Client();
    await other.onboard();
    expect((await config(other)).consented).toBe(false);
  });

  test('every generation needs consent first', async () => {
    const id = await finishedSession(c);
    const before = groqCalls().length;
    for (const r of [
      await summary(c, id),
      await c.post(`/api/ai/weekly/${thisMonday()}`, { locale: 'es' }),
      await c.post('/api/ai/program', { locale: 'es', notes: null }),
    ]) {
      expect(r.status).toBe(403);
      expect(r.body).toMatchObject({ error: 'ai_consent_required' });
    }
    expect(groqCalls().length).toBe(before);
    await consent(c);
    expect((await summary(c, id)).status).toBe(201);
    await consent(c, false);
    expect((await summary(c, id)).status).toBe(403);
  });

  test('unauthenticated generation is 401', async () => {
    const r = await new Client().post('/api/ai/program', { locale: 'es', notes: null });
    expect(r.status).toBe(401);
  });
});

describe('session summary', () => {
  beforeEach(async () => {
    await consent(c);
  });

  test('an unfinished session is 409, an unknown one 404, a bad locale 400', async () => {
    const open = await startStrength(c, 'Lower Body A', 1, utcDay());
    for (const r of [await summary(c, open), await c.get(`/api/ai/sessions/${open}/summary`)]) {
      expect(r.status).toBe(409);
      expect(r.body).toMatchObject({ error: 'session_not_finished' });
    }
    expect((await summary(c, newId())).status).toBe(404);
    expect((await c.get(`/api/ai/sessions/${newId()}/summary`)).status).toBe(404);
    expect((await c.get('/api/ai/sessions/nope/summary')).status).toBe(400);
    await c.mutate({ type: 'finishStrength', sessionId: open });
    expect((await summary(c, open, 'fr')).status).toBe(400);
    expect((await c.post(`/api/ai/sessions/${open}/summary`, {})).status).toBe(400);
  });

  test('a session of another athlete is 404', async () => {
    const other = new Client();
    await other.onboard(utcDay(-6));
    await consent(other);
    const id = await finishedSession(other);
    expect((await summary(c, id)).status).toBe(404);
    expect((await c.get(`/api/ai/sessions/${id}/summary`)).status).toBe(404);
  });

  test('generate, read back, regenerate replaces; the model sees no email', async () => {
    const id = await finishedSession(c);
    expect((await c.get(`/api/ai/sessions/${id}/summary`)).body).toBeNull();
    const from = groqCalls().length;
    const r = await summary(c, id, 'en');
    expect(r.status).toBe(201);
    expect(r.body).toMatchObject({
      kind: 'session', refKey: id, locale: 'en', model: 'openai/gpt-oss-120b',
      report: { headline: expect.any(String), summary: expect.any(String), highlights: ['Loads held'], concerns: [], recommendations: expect.any(Array) },
    });
    expect(Date.parse(r.body.createdAt)).toBeGreaterThan(Date.now() - 60_000);
    expect((await c.get<AiAnalysisDto>(`/api/ai/sessions/${id}/summary`)).body).toEqual(r.body);
    expect((await config(c)).remaining).toBe(DAILY_LIMIT - 1);

    const again = await summary(c, id, 'es');
    expect(again.status).toBe(201);
    expect(again.body.report.headline).not.toBe(r.body.report.headline);
    expect(again.body.locale).toBe('es');
    expect((await c.get<AiAnalysisDto>(`/api/ai/sessions/${id}/summary`)).body).toEqual(again.body);
    const [{ n }] = await sql<{ n: string }[]>`select count(*) n from ai_analyses where ref_key = ${id}`;
    expect(Number(n)).toBe(1);
    expect((await config(c)).remaining).toBe(DAILY_LIMIT - 2);

    // What went to Groq.
    const calls = callsSince(from);
    expect(calls).toHaveLength(2);
    const call = calls[0];
    expect(call.auth).toBe('Bearer test');
    expect(call.body).toMatchObject({ model: 'openai/gpt-oss-120b', reasoning_effort: 'low' });
    expect(call.body.max_completion_tokens).toBeGreaterThan(0);
    expect(call.body.response_format).toMatchObject({ type: 'json_schema', json_schema: { name: 'report', strict: true } });
    const sent = JSON.stringify(call.body);
    expect(sent).not.toContain(c.email);
    expect(sent).not.toContain('@');
    const input = JSON.parse(call.body.messages[1].content);
    expect(input.session.name).toBe('Lower Body A');
    expect(input.session.exercises[0].sets.some((s: { reps: number }) => s.reps === 10)).toBe(true);
    expect(input.athlete).toMatchObject({ unit: 'kg', gymDaysPerWeek: 4, experienceLevel: 'returning' });
    expect(call.body.messages[0].content).toContain('English');
    expect(calls[1].body.messages[0].content).toContain('español');
  });

  test('loads are sent in the athlete\'s unit', async () => {
    const lb = new Client();
    await lb.onboard(utcDay(-6), { preferredUnit: 'lb' });
    await consent(lb);
    const id = await finishedSession(lb);
    const from = groqCalls().length;
    expect((await summary(lb, id)).status).toBe(201);
    const input = JSON.parse(callsSince(from)[0].body.messages[1].content);
    expect(input.athlete.unit).toBe('lb');
    const done = input.session.exercises[0].sets.find((s: { reps: number | null }) => s.reps === 10);
    expect(done.weight).toBeCloseTo(60 / 0.45359237, 1);
  });
});

describe('weekly report', () => {
  beforeEach(async () => {
    await consent(c);
  });

  test('weekStart must be a Monday that is not in the future', async () => {
    const monday = thisMonday();
    for (const day of [addDays(monday, 1), addDays(monday, 3), addDays(monday, -1)]) {
      for (const r of [await c.get(`/api/ai/weekly/${day}`), await c.post(`/api/ai/weekly/${day}`, { locale: 'es' })]) {
        expect(r.status).toBe(400);
        expect(r.body).toMatchObject({ error: 'invalid_request' });
      }
    }
    const future = addDays(monday, 14);
    expect((await c.post(`/api/ai/weekly/${future}`, { locale: 'es' })).status).toBe(400);
    expect((await c.get(`/api/ai/weekly/${future}`)).status).toBe(400);
    expect((await c.get('/api/ai/weekly/not-a-date')).status).toBe(400);
    expect((await c.post(`/api/ai/weekly/${monday}`, { locale: 'xx' })).status).toBe(400);
  });

  test('generate, get, list newest first, regenerate replaces', async () => {
    const monday = thisMonday();
    expect((await c.get('/api/ai/weekly')).body).toEqual([]);
    expect((await c.get(`/api/ai/weekly/${monday}`)).body).toBeNull();
    await finishedSession(c);
    const from = groqCalls().length;
    const r = await c.post<AiAnalysisDto>(`/api/ai/weekly/${monday}`, { locale: 'es' });
    expect(r.status).toBe(201);
    expect(r.body).toMatchObject({ kind: 'week', refKey: monday, locale: 'es' });
    const input = JSON.parse(callsSince(from)[0].body.messages[1].content);
    expect(input.week.start).toBe(monday);
    expect(input.week.strengthSessions).toHaveLength(1);
    expect(input.week.strengthSessions[0].exercises[0]).toMatchObject({ completedWorkingSets: 1 });
    expect(input.weeklyProgressWithPreviousThreeWeeks).toHaveLength(4);
    expect(JSON.stringify(callsSince(from)[0].body)).not.toContain(c.email);
    expect((await c.get<AiAnalysisDto>(`/api/ai/weekly/${monday}`)).body).toEqual(r.body);

    const previous = addDays(monday, -7);
    const older = await c.post<AiAnalysisDto>(`/api/ai/weekly/${previous}`, { locale: 'en' });
    expect(older.status).toBe(201);
    const list = (await c.get<AiAnalysisDto[]>('/api/ai/weekly')).body;
    expect(list.map((a) => a.refKey)).toEqual([monday, previous]);

    const again = await c.post<AiAnalysisDto>(`/api/ai/weekly/${monday}`, { locale: 'es' });
    expect(again.body.report.headline).not.toBe(r.body.report.headline);
    const list2 = (await c.get<AiAnalysisDto[]>('/api/ai/weekly')).body;
    expect(list2).toHaveLength(2);
    expect(list2[0]).toEqual(again.body);
    // Session analyses are not in the weekly list.
    expect(list2.every((a) => a.kind === 'week')).toBe(true);
  });
});

describe('coach read-as', () => {
  test('a linked coach reads analyses but can never generate', async () => {
    await consent(c);
    const id = await finishedSession(c);
    const monday = thisMonday();
    const s = await summary(c, id);
    const w = await c.post<AiAnalysisDto>(`/api/ai/weekly/${monday}`, { locale: 'es' });
    expect(s.status).toBe(201);

    const coach = new Client();
    await coach.onboard(utcDay(-6));
    await makeCoach(coach);
    // Not linked yet.
    const athleteId = await athleteIdOf(c);
    const h = { [HDR]: athleteId };
    expect((await coach.req('GET', `/api/ai/weekly/${monday}`, undefined, h)).status).toBe(404);
    await linkCoach(coach, c);
    // Even with the coach's own consent and quota, POST with the header is refused.
    await consent(coach);
    const from = groqCalls().length;
    for (const [url, body] of [
      [`/api/ai/sessions/${id}/summary`, { locale: 'es' }],
      [`/api/ai/weekly/${monday}`, { locale: 'es' }],
      ['/api/ai/program', { locale: 'es', notes: null }],
    ] as const) {
      const r = await coach.req('POST', url, body, h);
      expect(r.status).toBe(403);
      expect(r.body).toMatchObject({ error: 'coach_read_only' });
    }
    expect(groqCalls().length).toBe(from);

    expect((await coach.req<AiAnalysisDto>('GET', `/api/ai/weekly/${monday}`, undefined, h)).body).toEqual(w.body);
    expect((await coach.req<AiAnalysisDto[]>('GET', '/api/ai/weekly', undefined, h)).body).toEqual([w.body]);
    expect((await coach.req<AiAnalysisDto>('GET', `/api/ai/sessions/${id}/summary`, undefined, h)).body).toEqual(s.body);
    // Without the header the coach sees their own (empty) analyses.
    expect((await coach.get('/api/ai/weekly')).body).toEqual([]);
    expect(await config(coach)).toMatchObject({ remaining: DAILY_LIMIT });
  });
});

describe('quota and failures', () => {
  test('the sixth generation in 24 h is 429 ai_quota; the window is rolling', async () => {
    await consent(c);
    const id = await finishedSession(c);
    for (let i = 0; i < DAILY_LIMIT; i++) expect((await summary(c, id)).status).toBe(201);
    expect((await config(c)).remaining).toBe(0);
    const from = groqCalls().length;
    for (const r of [
      await summary(c, id),
      await c.post(`/api/ai/weekly/${thisMonday()}`, { locale: 'es' }),
      await c.post('/api/ai/program', { locale: 'es', notes: null }),
    ]) {
      expect(r.status).toBe(429);
      expect(r.body).toMatchObject({ error: 'ai_quota' });
    }
    expect(groqCalls().length).toBe(from);
    // Another user has their own quota.
    const other = new Client();
    await other.onboard();
    expect((await config(other)).remaining).toBe(DAILY_LIMIT);
    // Generations older than 24 h free slots.
    await sql`update ai_generations set created_at = now() - interval '25 hours' where id in (
      select id from ai_generations where user_id = (select id from users where email = ${c.email}) limit 2)`;
    expect((await config(c)).remaining).toBe(2);
    expect((await summary(c, id)).status).toBe(201);
    expect((await config(c)).remaining).toBe(1);
  });

  test('a Groq failure is 502 ai_unavailable and nothing is stored or counted', async () => {
    await consent(c);
    const before = (await c.get<ProgramDto[]>('/api/programs')).body.length;
    const from = groqCalls().length;
    const r = await c.post('/api/ai/program', { locale: 'es', notes: 'FAKE_FAIL' } satisfies AiProgramRequest);
    expect(r.status).toBe(502);
    expect(r.body).toMatchObject({ error: 'ai_unavailable' });
    expect(callsSince(from)).toHaveLength(3); // programs get up to three attempts
    expect((await c.get<ProgramDto[]>('/api/programs')).body).toHaveLength(before);
    expect((await config(c)).remaining).toBe(DAILY_LIMIT);

    // Same for reports: a failing session note makes the fake answer 500.
    const id = await startStrength(c, 'Lower Body A', 1, utcDay());
    await c.mutate({ type: 'finishStrength', sessionId: id });
    await sql`update workout_sessions set notes = 'FAKE_FAIL' where id = ${id}`;
    expect((await summary(c, id)).status).toBe(502);
    expect((await c.get(`/api/ai/sessions/${id}/summary`)).body).toBeNull();
    expect((await config(c)).remaining).toBe(DAILY_LIMIT);
  });

  test('failures have their own cap, so they cannot spend provider tokens without limit', async () => {
    await consent(c);
    const fail = () => c.post('/api/ai/program', { locale: 'es', notes: 'FAKE_FAIL' });
    for (let i = 0; i < DAILY_LIMIT; i++) {
      expect((await config(c)).remaining).toBe(DAILY_LIMIT);
      expect((await fail()).status).toBe(502);
    }
    expect((await config(c)).remaining).toBe(0);
    const from = groqCalls().length;
    const r = await fail();
    expect(r.status).toBe(429);
    expect(r.body).toMatchObject({ error: 'ai_quota' });
    expect(groqCalls().length).toBe(from);
    // The window is rolling.
    await sql`update ai_generations set created_at = now() - interval '25 hours'
      where user_id = (select id from users where email = ${c.email})`;
    expect((await config(c)).remaining).toBe(DAILY_LIMIT);
  });

  test('invalid output is retried, then 502 without storing or counting', async () => {
    await consent(c);
    const from = groqCalls().length;
    const r = await c.post('/api/ai/program', { locale: 'es', notes: 'FAKE_INVALID' });
    expect(r.status).toBe(502);
    expect(r.body).toMatchObject({ error: 'ai_unavailable' });
    expect(callsSince(from)).toHaveLength(3);
    expect((await config(c)).remaining).toBe(DAILY_LIMIT);
    const [{ n }] = await sql<{ n: string }[]>`select count(*) n from training_programs where athlete_id = ${await athleteIdOf(c)} and status = 'draft'`;
    expect(Number(n)).toBe(0);
  });

  test('invalid output once is recovered by the retry, which carries the rejection', async () => {
    await consent(c);
    const from = groqCalls().length;
    const r = await c.post<ProgramDto>('/api/ai/program', { locale: 'es', notes: 'FAKE_FLAKY' });
    expect(r.status).toBe(201);
    const calls = callsSince(from);
    expect(calls[1].body.messages[1].content).toContain('previous answer was rejected');
    // The fake's program is valid but thin: a correction is asked for, and the program is kept anyway.
    expect(calls).toHaveLength(3);
    expect(calls[2].body.messages[1].content).toContain('a coach would correct');
    expect((await config(c)).remaining).toBe(DAILY_LIMIT - 1);
  });
});

describe('AI program', () => {
  beforeEach(async () => {
    await consent(c);
  });

  test('builds a valid draft of the athlete that can be edited and started', async () => {
    const from = groqCalls().length;
    const r = await c.post<ProgramDto>('/api/ai/program', { locale: 'es', notes: 'no tengo barra' } satisfies AiProgramRequest);
    expect(r.status).toBe(201);
    expect(r.body).toMatchObject({ name: 'Fake program', status: 'draft', startDate: null, durationWeeks: 8, goals: ['strength'] });
    expect((await config(c)).remaining).toBe(DAILY_LIMIT - 1);

    const doc = (await c.get<ProgramDocument>(`/api/programs/${r.body.id}/document`)).body;
    expect(doc.weeks.map((w) => w.weekNumber)).toEqual([1, 2, 3, 4, 5, 6, 7, 8]);
    expect(doc.weeks.filter((w) => w.isDeload).map((w) => w.weekNumber)).toEqual([4, 8]);
    expect(doc.phases).toMatchObject([{ phaseNumber: 1, startWeek: 1, endWeek: 4 }, { phaseNumber: 2, startWeek: 5, endWeek: 8 }]);
    expect(doc.templates.filter((t) => t.sessionType === 'strength')).toHaveLength(4); // gymDaysPerWeek
    expect(doc.templates[0].cardio).toHaveLength(1);
    for (const t of doc.templates) for (const e of t.exercises) expect(e.exerciseId ?? e.mobilityExerciseId).toBeTruthy();

    // It is a normal program: the saved document validates again and it starts.
    const saved = await c.put(`/api/programs/${r.body.id}/document`, { document: doc, today: utcDay() });
    expect(saved.status).toBe(200);
    expect((await c.post(`/api/programs/${r.body.id}/start`, { start: utcDay(1) })).status).toBe(200);
    const list = (await c.get<ProgramDto[]>('/api/programs')).body;
    expect(list.find((p) => p.id === r.body.id)!.status).toBe('active');

    // What the model was given.
    const call = callsSince(from)[0];
    expect(call.body.response_format).toMatchObject({ type: 'json_schema', json_schema: { name: 'program', strict: true } });
    const schema = call.body.response_format.json_schema!.schema;
    const keys: string[] = schema.properties.templates.items.properties.exercises.items.properties.exerciseKey.enum;
    expect(keys).toContain('back_squat');
    expect(JSON.stringify(call.body)).not.toContain(c.email);
    const input = JSON.parse(call.body.messages[1].content);
    expect(input.request.notes).toBe('no tengo barra');
    expect(input.constraints.strengthSessionsPerWeek).toBe(4);
  });

  test('injury notes and the unit reach the prompt; custom exercises are offered by id', async () => {
    const d = new Client();
    await d.onboard(utcDay(-6), { injuryNotes: 'dolor de rodilla izquierda', gymDaysPerWeek: 3, preferredUnit: 'lb' });
    await consent(d);
    // Insert a custom exercise directly.
    const customId = newId();
    await sql`insert into exercises (id, owner_user_id, name, category, body_region, load_type, is_custom)
      values (${customId}, (select id from users where email = ${d.email}), 'My lift', 'strength', 'upper', 'machine', true)`;
    const from = groqCalls().length;
    const r = await d.post<ProgramDto>('/api/ai/program', { locale: 'en', notes: null });
    expect(r.status).toBe(201);
    const call = callsSince(from)[0];
    const input = JSON.parse(call.body.messages[1].content);
    expect(input.athlete.injuryNotes).toBe('dolor de rodilla izquierda');
    expect(input.athlete.unit).toBe('lb');
    expect(input.constraints.strengthSessionsPerWeek).toBe(3);
    expect(call.body.messages[0].content).toMatch(/injur|lesi/i);
    const keys: string[] = call.body.response_format.json_schema!.schema.properties.templates.items.properties.exercises.items.properties.exerciseKey.enum;
    expect(keys).toContain(customId);
    // Another user's custom exercise is not offered.
    const call2from = groqCalls().length;
    await c.post('/api/ai/program', { locale: 'en', notes: null });
    const keys2: string[] = callsSince(call2from)[0].body.response_format.json_schema!.schema.properties.templates.items.properties.exercises.items.properties.exerciseKey.enum;
    expect(keys2).not.toContain(customId);
    const doc = (await d.get<ProgramDocument>(`/api/programs/${r.body.id}/document`)).body;
    expect(doc.templates.filter((t) => t.sessionType === 'strength')).toHaveLength(3);
  });

  test('request validation', async () => {
    expect((await c.post('/api/ai/program', { locale: 'es', notes: 'x'.repeat(501) })).status).toBe(400);
    expect((await c.post('/api/ai/program', { notes: null })).status).toBe(400);
    expect((await c.post('/api/ai/program', { locale: 'es', notes: 5 })).status).toBe(400);
    expect((await c.post('/api/ai/program', { locale: 'es' })).status).toBe(201); // notes may be omitted
    expect((await c.post('/api/ai/program', { locale: 'en', notes: null })).status).toBe(201);
  });

  test('requires an athlete', async () => {
    const fresh = new Client();
    await fresh.register();
    await consent(fresh);
    const r = await fresh.post('/api/ai/program', { locale: 'es', notes: null });
    expect(r.status).toBe(409);
    expect(r.body).toMatchObject({ error: 'onboarding_required' });
  });
});

describe('account', () => {
  test('analyses and generation counters are exported and deleted with the account', async () => {
    await consent(c);
    const id = await finishedSession(c);
    expect((await summary(c, id)).status).toBe(201);
    const exp = await c.get<{ tables: Record<string, { ref_key: string }[]> }>('/api/account/export');
    expect(exp.status).toBe(200);
    expect(exp.body.tables.ai_analyses.map((a) => a.ref_key)).toEqual([id]);

    const [{ uid }] = await sql<{ uid: string }[]>`select id as uid from users where email = ${c.email}`;
    expect((await sql`select 1 from ai_generations where user_id = ${uid}`).length).toBe(1);
    const r = await c.post('/api/account/delete', { password: 'correct horse battery' });
    expect(r.status).toBe(200);
    expect(await sql`select 1 from ai_analyses where ref_key = ${id}`).toHaveLength(0);
    expect(await sql`select 1 from ai_generations where user_id = ${uid}`).toHaveLength(0);
  });
});
