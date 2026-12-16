import type { AccountExport, AuthConfigDto, ImportResultDto, MeResponse } from '@forge/domain';
import { expect, test } from 'vitest';
import { Client, logSet, mailsTo, mailToken, newId, sql, startStrength, waitForMail } from './helpers.ts';

const PASSWORD = 'correct horse battery';
const email = () => `acct-${newId()}@example.com`;
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));

async function raw(c: Client, method: string, url: string, body?: unknown) {
  const res = await fetch(new URL(url, (await import('./helpers.ts')).base), {
    method,
    headers: { ...(body === undefined ? {} : { 'content-type': 'application/json' }), ...(c.cookie ? { cookie: c.cookie } : {}) },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  return res;
}

test('auth config reports email as enabled', async () => {
  const r = await new Client().get<AuthConfigDto>('/api/auth/config');
  expect(r.body).toEqual({ allowRegistration: true, emailEnabled: true });
});

test('registration sends a verification link that verifies once', async () => {
  const c = new Client();
  const addr = email();
  await c.register(addr);
  expect((await c.get<MeResponse>('/api/auth/me')).body.user.emailVerified).toBe(false);
  const mail = await waitForMail(addr);
  expect(mail.subject).toContain('FORGE');
  expect(mail.raw).toContain('multipart/alternative');
  const token = mailToken(mail, 'verify-email');

  expect((await new Client().post('/api/auth/verify', { token: 'nope' })).status).toBe(400);
  const ok = await new Client().post('/api/auth/verify', { token });
  expect(ok.status).toBe(200);
  expect((await c.get<MeResponse>('/api/auth/me')).body.user.emailVerified).toBe(true);
  const again = await new Client().post('/api/auth/verify', { token });
  expect(again.status).toBe(400);
  expect(again.body).toMatchObject({ error: 'invalid_token' });
  expect((await c.post('/api/auth/verify/send', { locale: 'en' })).status).toBe(409);
});

test('verification mail can be resent up to 3 times per hour', async () => {
  const c = new Client();
  const addr = email();
  await c.register(addr);
  await waitForMail(addr, 1);
  expect((await c.post('/api/auth/verify/send', { locale: 'en' })).status).toBe(200);
  expect((await c.post('/api/auth/verify/send', { locale: 'en' })).status).toBe(200);
  const limited = await c.post('/api/auth/verify/send', { locale: 'en' });
  expect(limited.status).toBe(429);
  expect(limited.body).toMatchObject({ error: 'rate_limited' });
  expect(mailsTo(addr)[1].subject).toBe('Confirm your FORGE email');
  expect((await new Client().post('/api/auth/verify/send', {})).status).toBe(401);
});

test('forgot password never reveals accounts; reset signs everyone out', async () => {
  const unknown = email();
  const r = await new Client().post('/api/auth/password/forgot', { email: unknown, locale: 'es' });
  expect(r.status).toBe(200);
  expect(r.body).toEqual({ ok: true });

  const a = new Client();
  const addr = email();
  await a.register(addr);
  await waitForMail(addr, 1); // verification
  const b = new Client();
  await b.post('/api/auth/login', { email: addr, password: PASSWORD });

  expect((await new Client().post('/api/auth/password/forgot', { email: addr, locale: 'en' })).body).toEqual({ ok: true });
  const mail = await waitForMail(addr, 2);
  expect(mail.subject).toBe('Reset your FORGE password');
  const token = mailToken(mail, 'reset-password');
  await sleep(300);
  expect(mailsTo(unknown)).toHaveLength(0);

  expect((await new Client().post('/api/auth/password/reset', { token, password: 'short' })).status).toBe(400);
  const reset = await new Client().post('/api/auth/password/reset', { token, password: 'brand new passphrase' });
  expect(reset.status).toBe(200);
  expect((await a.get('/api/auth/me')).status).toBe(401);
  expect((await b.get('/api/auth/me')).status).toBe(401);
  expect((await new Client().post('/api/auth/login', { email: addr, password: PASSWORD })).status).toBe(401);
  const login = new Client();
  const li = await login.post<MeResponse>('/api/auth/login', { email: addr, password: 'brand new passphrase' });
  expect(li.status).toBe(200);
  expect(li.body.user.emailVerified).toBe(true);
  const reuse = await new Client().post('/api/auth/password/reset', { token, password: 'another passphrase' });
  expect(reuse.body).toMatchObject({ error: 'invalid_token' });
});

test('an older reset link stops working after a newer one is used', async () => {
  const addr = email();
  await new Client().register(addr);
  await waitForMail(addr, 1);
  await new Client().post('/api/auth/password/forgot', { email: addr, locale: 'es' });
  const first = mailToken(await waitForMail(addr, 2), 'reset-password');
  await new Client().post('/api/auth/password/forgot', { email: addr, locale: 'es' });
  const second = mailToken(await waitForMail(addr, 3), 'reset-password');
  expect((await new Client().post('/api/auth/password/reset', { token: second, password: 'second passphrase' })).status).toBe(200);
  expect((await new Client().post('/api/auth/password/reset', { token: first, password: 'first passphrase!' })).status).toBe(400);
});

test('changing the password checks the current one and keeps only this session', async () => {
  const a = new Client();
  const addr = email();
  await a.register(addr);
  const b = new Client();
  await b.post('/api/auth/login', { email: addr, password: PASSWORD });

  const bad = await a.post('/api/auth/password/change', { currentPassword: 'not the password', newPassword: 'a new passphrase' });
  expect(bad.status).toBe(400);
  expect(bad.body).toMatchObject({ error: 'wrong_password' });
  expect((await b.get('/api/auth/me')).status).toBe(200);

  expect((await a.post('/api/auth/password/change', { currentPassword: PASSWORD, newPassword: 'a new passphrase' })).status).toBe(200);
  expect((await a.get('/api/auth/me')).status).toBe(200);
  expect((await b.get('/api/auth/me')).status).toBe(401);
  expect((await new Client().post('/api/auth/login', { email: addr, password: PASSWORD })).status).toBe(401);
  expect((await new Client().post('/api/auth/login', { email: addr, password: 'a new passphrase' })).status).toBe(200);
});

test('export json has every table and no password hash; csv lists completed sets', async () => {
  const c = new Client();
  await c.onboard();
  const id = await startStrength(c, 'Lower Body A');
  const row = (await c.live(id)).exercises[0];
  expect((await logSet(c, id, row.row.id, { weight: 60, unit: 'kg', reps: 10, rir: 2 })).status).toBe(200);
  await c.post('/api/athlete/measurements', { measuredOn: '2026-10-26', weightKg: 83.4 });

  const res = await raw(c, 'GET', '/api/account/export?format=json');
  expect(res.status).toBe(200);
  expect(res.headers.get('content-disposition')).toMatch(/^attachment; filename="forge-export-\d{4}-\d{2}-\d{2}\.json"$/);
  const text = await res.text();
  expect(text).not.toContain('password_hash');
  const data = JSON.parse(text) as AccountExport;
  expect(data).toMatchObject({ format: 'forge-export', version: 1 });
  expect(data.tables.users).toHaveLength(1);
  expect(data.tables.athletes).toHaveLength(1);
  expect(data.tables.training_programs.length).toBeGreaterThan(0);
  expect(data.tables.workout_sets.length).toBeGreaterThan(0);
  expect(data.tables.athlete_measurements.length).toBeGreaterThan(1);
  expect(data.tables).not.toHaveProperty('auth_sessions');

  const csv = await raw(c, 'GET', '/api/account/export?format=csv');
  expect(csv.headers.get('content-type')).toContain('text/csv');
  expect(csv.headers.get('content-disposition')).toMatch(/filename="forge-export-.*\.csv"/);
  const lines = (await csv.text()).trim().split('\n');
  expect(lines[0]).toBe('date,session,exercise,set_number,set_type,weight,unit,reps,rir,rpe,notes');
  expect(lines).toHaveLength(2);
  expect(lines[1]).toContain('Sentadilla con barra');
  expect(lines[1]).toContain(',60,kg,10,2,');

  expect((await new Client().get('/api/account/export')).status).toBe(401);
  expect((await c.get('/api/account/export?format=xml')).status).toBe(400);
});

test('delete account removes the user; login then fails', async () => {
  const c = new Client();
  await c.onboard();
  const me = (await c.get<MeResponse>('/api/auth/me')).body;
  const wrong = await c.post('/api/account/delete', { password: 'definitely wrong' });
  expect(wrong.status).toBe(400);
  expect(wrong.body).toMatchObject({ error: 'wrong_password' });

  expect((await c.post('/api/account/delete', { password: PASSWORD })).status).toBe(200);
  expect((await c.get('/api/auth/me')).status).toBe(401);
  expect((await new Client().post('/api/auth/login', { email: me.user.email, password: PASSWORD })).status).toBe(401);
  expect((await sql`select count(*)::int as n from athletes where id = ${me.athlete!.id}`)[0].n).toBe(0);
});

test('export, delete and import into a fresh account restores the data', async () => {
  const c = new Client();
  await c.onboard();
  const id = await startStrength(c, 'Lower Body A');
  const row = (await c.live(id)).exercises[0];
  await logSet(c, id, row.row.id, { weight: 62.5, unit: 'kg', reps: 8 });
  await c.post('/api/athlete/measurements', { measuredOn: '2026-10-26', weightKg: 83.4 });
  const me = (await c.get<MeResponse>('/api/auth/me')).body;
  const before = await c.get('/api/history/sessions');
  const exported = (await c.get<AccountExport>('/api/account/export?format=json')).body;

  expect((await c.post('/api/account/delete', { password: PASSWORD })).status).toBe(200);

  const d = new Client();
  await d.register();
  const imp = await d.post<ImportResultDto>('/api/account/import', exported);
  expect(imp.status).toBe(201);
  expect(imp.body.counts.athletes).toBe(1);
  expect(imp.body.counts.workout_sets).toBeGreaterThan(0);

  const me2 = (await d.get<MeResponse>('/api/auth/me')).body;
  expect(me2.athlete?.id).toBe(me.athlete!.id);
  expect(me2.athlete?.displayName).toBe('Test');
  expect(me2.user.email).not.toBe(me.user.email);
  const [{ owner }] = await sql`select user_id as owner from athletes where id = ${me.athlete!.id}`;
  expect(owner).toBe(me2.user.id);
  expect((await d.get('/api/history/sessions')).body).toEqual(before.body);
  const live = await d.live(id);
  expect(live.exercises[0].sets.some((s) => s.weight === 62.5 && s.reps === 8)).toBe(true);
  expect((await d.get<{ weightKg: number }[]>('/api/athlete/measurements')).body.some((m) => m.weightKg === 83.4)).toBe(true);

  // Importing again: the account now has an athlete.
  const second = await d.post('/api/account/import', exported);
  expect(second.status).toBe(409);
  expect(second.body).toMatchObject({ error: 'account_not_empty' });
});

test('import refuses ids that exist, bad formats and foreign references', async () => {
  const owner = new Client();
  await owner.onboard();
  const exported = (await owner.get<AccountExport>('/api/account/export?format=json')).body;

  const other = new Client();
  await other.register();
  const dup = await other.post('/api/account/import', exported);
  expect(dup.status).toBe(409);
  expect(dup.body).toMatchObject({ error: 'already_imported' });

  expect((await other.post('/api/account/import', { ...exported, version: 2 })).body).toMatchObject({ error: 'invalid_export' });
  expect((await other.post('/api/account/import', { ...exported, format: 'x' })).status).toBe(400);
  expect((await other.post('/api/account/import', { ...exported, tables: { auth_sessions: [] } })).status).toBe(400);
  expect((await new Client().post('/api/account/import', exported)).status).toBe(401);

  // A crafted export cannot attach rows to someone else's athlete.
  const victim = (await owner.get<MeResponse>('/api/auth/me')).body.athlete!.id;
  const crafted: AccountExport = {
    ...exported,
    tables: {
      athletes: [{ ...exported.tables.athletes[0], id: newId() }],
      athlete_measurements: [{ id: newId(), athlete_id: victim, measured_on: '2026-01-01', weight_kg: 1, created_at: new Date().toISOString(), updated_at: new Date().toISOString(), edited_at: null, waist_cm: null, hip_cm: null, chest_cm: null, arm_cm: null, thigh_cm: null, body_fat_percent: null, notes: null }],
    },
  };
  expect((await other.post('/api/account/import', crafted)).status).toBe(201);
  const rows = await sql`select athlete_id from athlete_measurements where measured_on = '2026-01-01'`;
  expect(rows).toHaveLength(1);
  expect(rows[0].athlete_id).not.toBe(victim);
});

test('client errors are accepted, validated and need no session', async () => {
  const report = { message: 'boom', stack: 'at x', url: 'https://x/y', userAgent: 'vitest', appVersion: '1.0.0' };
  const r = await new Client().req('POST', '/api/client-errors', report);
  expect(r.status).toBe(204);
  const signedIn = new Client();
  await signedIn.register();
  expect((await signedIn.post('/api/client-errors', { ...report, stack: null, appVersion: null })).status).toBe(204);
  expect((await new Client().post('/api/client-errors', { ...report, message: 'x'.repeat(2001) })).status).toBe(400);
  expect((await new Client().post('/api/client-errors', { ...report, stack: 'x'.repeat(8001) })).status).toBe(400);
});

test('requests carry an id, Vary and a database-backed health check', async () => {
  const c = new Client();
  const r = await c.get('/api/health');
  expect(r.status).toBe(200);
  expect(r.headers.get('x-request-id')).toMatch(/^[A-Za-z0-9._-]+$/);
  expect(r.headers.get('vary')).toContain('X-Forge-Athlete');
  const own = await c.req('GET', '/api/auth/config', undefined, { 'x-request-id': 'my-id-123' });
  expect(own.headers.get('x-request-id')).toBe('my-id-123');
  const bad = await c.req('GET', '/api/auth/config', undefined, { 'x-request-id': 'bad id with spaces' });
  expect(bad.headers.get('x-request-id')).not.toBe('bad id with spaces');
});
