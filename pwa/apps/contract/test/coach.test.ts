import type {
  ActiveProgramResponse,
  AthleteCoachDto,
  CoachAthleteDto,
  CoachInviteDto,
  CoachInvitePreviewDto,
  MeResponse,
  UserDto,
} from '@forge/domain';
import { beforeEach, expect, test } from 'vitest';
import { addDays, Client, newId, sql, startStrength, utcDay } from './helpers.ts';

const HDR = 'X-Forge-Athlete';
let coach: Client;
let ath: Client;
let athleteId: string;

async function meId(c: Client) {
  return (await c.get<MeResponse>('/api/auth/me')).body.athlete!.id;
}

async function link(): Promise<AthleteCoachDto> {
  const inv = (await coach.post<CoachInviteDto>('/api/coach/invites')).body;
  const r = await ath.post<AthleteCoachDto>(`/api/invites/${inv.code}/accept`);
  expect(r.status).toBe(201);
  return r.body;
}

beforeEach(async () => {
  coach = new Client();
  await coach.onboard(utcDay(-6), { displayName: 'Zed Coach' });
  expect((await coach.post<UserDto>('/api/coach/enable')).body.isCoach).toBe(true);
  ath = new Client();
  await ath.onboard(utcDay(-6), { displayName: 'Ana' });
  athleteId = await meId(ath);
});

test('non-coach is refused on /api/coach/*, enable flips the flag', async () => {
  for (const [m, u] of [
    ['GET', '/api/coach/invites'],
    ['POST', '/api/coach/invites'],
    ['GET', '/api/coach/athletes'],
    ['DELETE', `/api/coach/athletes/${athleteId}`],
  ] as const) {
    const r = await ath.req(m, u, m === 'POST' ? {} : undefined);
    expect(r.status).toBe(403);
    expect(r.body).toMatchObject({ error: 'not_coach' });
  }
  const me = await coach.get<MeResponse>('/api/auth/me');
  expect(me.body.user.isCoach).toBe(true);
});

test('invites: format, list, delete, limit', async () => {
  const a = await coach.post<CoachInviteDto>('/api/coach/invites');
  expect(a.status).toBe(201);
  expect(a.body.code).toMatch(/^[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{8}$/);
  const days = (Date.parse(a.body.expiresAt) - Date.parse(a.body.createdAt)) / 86_400_000;
  expect(days).toBeCloseTo(7, 3);
  const b = await coach.post<CoachInviteDto>('/api/coach/invites');
  const list = await coach.get<CoachInviteDto[]>('/api/coach/invites');
  expect(list.body.map((i) => i.code)).toEqual([b.body.code, a.body.code]);

  expect((await ath.del(`/api/coach/invites/${a.body.code}`)).status).toBe(403);
  const other = new Client();
  await other.register();
  await other.post('/api/coach/enable');
  expect((await other.del(`/api/coach/invites/${a.body.code}`)).status).toBe(404);
  expect((await coach.del(`/api/coach/invites/${a.body.code}`)).body).toEqual({ ok: true });
  expect((await coach.del(`/api/coach/invites/${a.body.code}`)).status).toBe(404);
  expect((await coach.get<CoachInviteDto[]>('/api/coach/invites')).body).toHaveLength(1);

  for (let i = 0; i < 19; i++) expect((await coach.post('/api/coach/invites')).status).toBe(201);
  const over = await coach.post('/api/coach/invites');
  expect(over.status).toBe(409);
  expect(over.body).toMatchObject({ error: 'too_many_invites' });
});

test('preview needs no session; unknown, used and expired are 404', async () => {
  const inv = (await coach.post<CoachInviteDto>('/api/coach/invites')).body;
  const anon = new Client();
  const p = await anon.get<CoachInvitePreviewDto>(`/api/invites/${inv.code}`);
  expect(p.status).toBe(200);
  expect(p.body.coachName).toBe('Zed Coach');
  expect(p.body.expiresAt).toBe(inv.expiresAt);
  expect((await anon.get('/api/invites/ZZZZZZZZ')).status).toBe(404);

  await sql`update coach_invites set expires_at = now() - interval '1 minute' where code = ${inv.code}`;
  expect((await anon.get(`/api/invites/${inv.code}`)).status).toBe(404);
  expect((await ath.post(`/api/invites/${inv.code}/accept`)).status).toBe(404);

  const inv2 = (await coach.post<CoachInviteDto>('/api/coach/invites')).body;
  expect((await ath.post(`/api/invites/${inv2.code}/accept`)).status).toBe(201);
  expect((await anon.get(`/api/invites/${inv2.code}`)).status).toBe(404);
  expect((await ath.post(`/api/invites/${inv2.code}/accept`)).status).toBe(404);
});

test('preview falls back to the email local part for a coach without a profile', async () => {
  const c = new Client();
  const email = await c.register();
  await c.post('/api/coach/enable');
  const inv = (await c.post<CoachInviteDto>('/api/coach/invites')).body;
  expect((await new Client().get<CoachInvitePreviewDto>(`/api/invites/${inv.code}`)).body.coachName).toBe(email.split('@')[0]);
});

test('accept: 201, then another invite gives 200 with the same link; own invite 409; needs onboarding', async () => {
  const first = await link();
  expect(first.coachName).toBe('Zed Coach');
  const inv = (await coach.post<CoachInviteDto>('/api/coach/invites')).body;
  const again = await ath.post<AthleteCoachDto>(`/api/invites/${inv.code}/accept`);
  expect(again.status).toBe(200);
  expect(again.body.linkId).toBe(first.linkId);
  expect((await ath.get<AthleteCoachDto[]>('/api/athlete/coaches')).body).toHaveLength(1);
  expect((await coach.get<CoachInviteDto[]>('/api/coach/invites')).body).toHaveLength(0);

  const own = (await coach.post<CoachInviteDto>('/api/coach/invites')).body;
  const r = await coach.post(`/api/invites/${own.code}/accept`);
  expect(r.status).toBe(409);
  expect(r.body).toMatchObject({ error: 'own_invite' });
  expect((await coach.get<CoachInviteDto[]>('/api/coach/invites')).body).toHaveLength(1);

  const fresh = new Client();
  await fresh.register();
  const r2 = await fresh.post(`/api/invites/${own.code}/accept`);
  expect(r2.status).toBe(409);
  expect(r2.body).toMatchObject({ error: 'onboarding_required' });
});

test('coach athletes summary', async () => {
  await link();
  const empty = (await coach.get<CoachAthleteDto[]>('/api/coach/athletes')).body;
  expect(empty).toHaveLength(1);
  expect(empty[0]).toMatchObject({ athleteId, displayName: 'Ana', lastSessionOn: null, latestCheckin: null });
  expect(empty[0].activeProgram).toMatchObject({ startDate: utcDay(-6) });

  const [{ n }] = await sql`select count(*)::int n from scheduled_workouts sw join training_programs p on p.id = sw.program_id
    where p.athlete_id = ${athleteId} and sw.session_type <> 'rest' and sw.scheduled_date between ${addDays(utcDay(), -27)} and ${utcDay()}`;
  expect(empty[0].adherence).toEqual({ scheduled: n, done: 0 });
  expect(n).toBeGreaterThan(0);

  const sid = await startStrength(ath, 'Lower Body A', 1);
  await ath.mutate({ type: 'finishStrength', sessionId: sid });
  await ath.put(`/api/recovery/checkins/${utcDay()}`, {
    sleepHours: 8, sleepQuality: 4, energy: 4, fatigue: 2, soreness: 2, stress: 2,
    jointDiscomfort: false, discomfortLocations: [], discomfortAltersMovement: false, comments: null,
  });
  const [sess] = await sql`select performed_on::text d from workout_sessions where id = ${sid}`;
  const s = (await coach.get<CoachAthleteDto[]>('/api/coach/athletes')).body[0];
  expect(s.lastSessionOn).toBe(sess.d);
  expect(s.adherence).toEqual({ scheduled: n, done: 1 });
  expect(s.latestCheckin).toEqual({ date: utcDay(), status: 'normal' });

  const second = new Client();
  await second.onboard(utcDay(-6), { displayName: 'Aaron' });
  const inv = (await coach.post<CoachInviteDto>('/api/coach/invites')).body;
  await second.post(`/api/invites/${inv.code}/accept`);
  expect((await coach.get<CoachAthleteDto[]>('/api/coach/athletes')).body.map((a) => a.displayName)).toEqual(['Aaron', 'Ana']);
});

test('read-as-athlete: GETs serve the athlete, writes and unlinked are refused', async () => {
  await link();
  const sid = await startStrength(ath, 'Lower Body A', 1);
  await ath.post('/api/athlete/measurements', { measuredOn: '2026-10-26', weightKg: 83.4 });
  const h = { [HDR]: athleteId };

  const mine = (await ath.get<ActiveProgramResponse>('/api/programs/active')).body;
  const asCoach = await coach.req<ActiveProgramResponse>('GET', '/api/programs/active', undefined, h);
  expect(asCoach.status).toBe(200);
  expect(asCoach.body.program.id).toBe(mine.program.id);
  expect(asCoach.body.schedule).toEqual(mine.schedule);

  for (const url of [
    '/api/progress/weekly',
    '/api/recovery/checkins',
    '/api/history/sessions',
    `/api/sessions/${sid}/live`,
    '/api/athlete/measurements',
  ]) {
    const a = await ath.get(url);
    const c = await coach.req('GET', url, undefined, h);
    expect(c.status, url).toBe(200);
    expect(c.body, url).toEqual(a.body);
  }
  expect((await coach.req<unknown[]>('GET', '/api/athlete/measurements', undefined, h)).body).toHaveLength(2);

  // Own data is unaffected without the header (the coach's own program).
  const own = (await coach.get<ActiveProgramResponse>('/api/programs/active')).body;
  expect(own.program.id).not.toBe(mine.program.id);

  const w = await coach.req('POST', '/api/athlete/measurements', { measuredOn: '2026-10-27', weightKg: 80 }, h);
  expect(w.status).toBe(403);
  expect(w.body).toMatchObject({ error: 'coach_read_only' });
  expect((await coach.req('PUT', `/api/recovery/checkins/${utcDay()}`, {}, h)).status).toBe(403);

  const stranger = new Client();
  await stranger.register();
  await stranger.post('/api/coach/enable');
  expect((await stranger.req('GET', '/api/programs/active', undefined, h)).status).toBe(404);
  expect((await ath.req('GET', '/api/programs/active', undefined, { [HDR]: athleteId })).status).toBe(404);
  expect((await coach.req('GET', '/api/programs/active', undefined, { [HDR]: newId() })).status).toBe(404);
  expect((await coach.req('GET', '/api/programs/active', undefined, { [HDR]: 'nope' })).status).toBe(400);
});

test('athlete removes the coach: access ends; coach drops the athlete', async () => {
  const l = await link();
  const h = { [HDR]: athleteId };
  expect((await coach.req('GET', '/api/programs/active', undefined, h)).status).toBe(200);

  // Only the athlete's own link can be removed.
  expect((await coach.del(`/api/athlete/coaches/${l.linkId}`)).status).toBe(404);
  expect((await ath.del(`/api/athlete/coaches/${newId()}`)).status).toBe(404);
  expect((await ath.del(`/api/athlete/coaches/${l.linkId}`)).body).toEqual({ ok: true });
  expect((await ath.get<AthleteCoachDto[]>('/api/athlete/coaches')).body).toEqual([]);
  expect((await coach.req('GET', '/api/programs/active', undefined, h)).status).toBe(404);
  expect((await coach.get<CoachAthleteDto[]>('/api/coach/athletes')).body).toEqual([]);

  await link();
  expect((await coach.del(`/api/coach/athletes/${newId()}`)).status).toBe(404);
  expect((await coach.del(`/api/coach/athletes/${athleteId}`)).body).toEqual({ ok: true });
  expect((await coach.req('GET', '/api/programs/active', undefined, h)).status).toBe(404);
  expect((await ath.get<AthleteCoachDto[]>('/api/athlete/coaches')).body).toEqual([]);
});
