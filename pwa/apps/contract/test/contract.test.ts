import { execFileSync } from 'node:child_process';
import { randomBytes, scryptSync } from 'node:crypto';
import { fileURLToPath } from 'node:url';
import {
  exerciseSeeds,
  mobilitySeeds,
  type ActiveProgramResponse,
  type MeasurementDto,
  type ProgramDetailResponse,
  type SessionPlan,
} from '@forge/domain';
import { beforeEach, expect, test } from 'vitest';
import { base, Client, newId, sql } from './helpers.ts';

let c: Client;
beforeEach(async () => {
  c = new Client();
  await c.onboard('2026-10-22'); // a Thursday
});

const active = async () => (await c.get<ActiveProgramResponse>('/api/programs/active')).body;
const templateId = async (key: string) => {
  const program = (await active()).program;
  const [t] = await sql`select id from workout_templates where program_id = ${program.id} and seed_key = ${key}`;
  return t.id as string;
};
const planOf = async (key: string, week: number) => {
  const id = await templateId(key);
  const s = (await active()).schedule.find((x) => x.templateId === id && x.weekNumber === week);
  return (await c.get<SessionPlan>(`/api/scheduled/${s!.id}/plan`)).body;
};

test('the seeds embedded in the server match packages/domain', () => {
  const script = fileURLToPath(new URL('../../../scripts/export-seeds.mjs', import.meta.url));
  execFileSync(process.execPath, [script, '--check'], { stdio: 'inherit' });
});

test('security headers and API errors', async () => {
  const r = await c.get('/api/health');
  expect(r.body).toEqual({ ok: true });
  expect(r.headers.get('content-security-policy')).toContain("script-src 'self'");
  expect(r.headers.get('x-frame-options')).toBe('SAMEORIGIN');
  expect(r.headers.get('x-content-type-options')).toBe('nosniff');

  expect(await c.get('/api/nope')).toMatchObject({ status: 404, body: { error: 'not_found' } });
  expect(await c.post('/api/health')).toMatchObject({ status: 404, body: { error: 'not_found' } });
  expect(await c.get('/api/scheduled/not-a-uuid/plan')).toMatchObject({ status: 400, body: { error: 'invalid_request' } });
  expect(await c.post('/api/mutations', { type: 'nope' })).toMatchObject({ status: 400, body: { error: 'invalid_request' } });
  expect((await c.get('/api/auth/config')).body).toEqual({ allowRegistration: true, emailEnabled: true });
});

test('a password hashed by the earlier Node server still signs in', async () => {
  const email = `legacy-${newId()}@example.com`;
  const salt = randomBytes(16);
  const key = scryptSync('correct horse battery', salt, 64, { N: 131072, r: 8, p: 1, maxmem: 256 * 1024 * 1024 });
  const hash = ['scrypt', 131072, 8, 1, salt.toString('base64url'), key.toString('base64url')].join('$');
  await sql`insert into users (id, email, password_hash) values (${newId()}, ${email}, ${hash})`;
  const u = new Client();
  expect((await u.post('/api/auth/login', { email, password: 'correct horse battery' })).status).toBe(200);
  expect((await u.post('/api/auth/login', { email, password: 'wrong horse battery' })).status).toBe(401);
});

test('the libraries are seeded once', async () => {
  const exercises = (await c.get<unknown[]>('/api/library/exercises')).body;
  const mobility = (await c.get<unknown[]>('/api/library/mobility')).body;
  expect(exercises).toHaveLength(exerciseSeeds.length);
  expect(mobility).toHaveLength(mobilitySeeds.length);
  const [{ n }] = await sql`select count(*)::int as n from exercises where seed_key = 'back_squat'`;
  expect(n).toBe(1);
});

test('onboarding stores the initial weight', async () => {
  const w = (await c.get<MeasurementDto>('/api/athlete/latest-weight')).body;
  expect(w).toMatchObject({ weightKg: 84, measuredOn: '2026-10-19' });
});

test('mid-week activation generates 96 dated sessions', async () => {
  const a = await active();
  expect(a.program.startDate).toBe('2026-10-22');
  expect(a.schedule).toHaveLength(96);
  expect(a.schedule[0].scheduledDate).toBe('2026-10-22');
  expect(a.schedule[0].nameSnapshot).toBe('Lower Body B');
  expect(a.schedule.every((x) => x.status === 'scheduled')).toBe(true);
  expect(a.schedule.filter((x) => x.weekNumber === 1)).toHaveLength(6);

  const d = (await c.get<ProgramDetailResponse>(`/api/programs/${a.program.id}`)).body;
  expect(d.phases).toHaveLength(4);
  expect(d.weeks).toHaveLength(16);
});

test('the start date can change until something is recorded', async () => {
  const id = (await active()).program.id;
  expect((await c.post(`/api/programs/${id}/activate`, { start: '2026-11-02' })).body).toEqual({ ok: true });
  const s = (await active()).schedule;
  expect(s).toHaveLength(96);
  expect(s[0].scheduledDate).toBe('2026-11-02');

  await sql`update scheduled_workouts set status = 'completed' where id = ${s[0].id}`;
  expect(await c.post(`/api/programs/${id}/activate`, { start: '2026-11-09' })).toMatchObject({
    status: 409,
    body: { error: 'cycle_started' },
  });
});

test('session plans apply the week rules', async () => {
  const w1 = await planOf('lower_a', 1);
  const squat = w1.exercises[0];
  expect(squat.name).toBe('Sentadilla con barra');
  expect(squat.prescription.sets).toBe(2);
  expect([squat.prescription.repsMin, squat.prescription.repsMax]).toEqual([10, 12]);
  expect([w1.week!.rirMin, w1.week!.rirMax]).toEqual([4, 5]);
  expect(w1.estimatedMinutes).toBeGreaterThan(0);

  expect((await planOf('lower_b', 1)).exercises.map((e) => e.name)).not.toContain('Nordic Hamstring Curl asistido');
  expect((await planOf('lower_b', 5)).exercises.map((e) => e.name)).toContain('Nordic Hamstring Curl asistido');

  const cardio = (await planOf('upper_a', 1)).cardio;
  expect(cardio).toHaveLength(1);
  expect(cardio[0].targetMinutes).toBe(8);
});

test('deleting a template keeps scheduled history', async () => {
  await sql`delete from workout_templates where id = ${await templateId('mobility')}`;
  const s = (await active()).schedule;
  expect(s).toHaveLength(96);
  const mobility = s.filter((x) => x.nameSnapshot === 'Movilidad y recuperación');
  expect(mobility).toHaveLength(16);
  expect(mobility.every((x) => x.templateId === null)).toBe(true);
  expect((await c.get(`/api/scheduled/${mobility[0].id}/plan`)).body).toBeNull();
});

test('the PWA routes fall back to the app shell only when built', async () => {
  const r = await fetch(`${base}/train`);
  expect(r.status).toBe(404); // the test server runs without a built web app
});
