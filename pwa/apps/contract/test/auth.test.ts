import type { ActiveProgramResponse, MeResponse } from '@forge/domain';
import { expect, test } from 'vitest';
import { Client, newId } from './helpers.ts';

const tag = newId();

test('register, me, logout and login', async () => {
  const c = new Client();
  const email = await c.register(`Someone-${tag}@Example.com `);
  expect(email).toBe(`Someone-${tag}@Example.com `);
  let me = await c.get<MeResponse>('/api/auth/me');
  expect(me.body.user.email).toBe(`someone-${tag}@example.com`);
  expect(me.body.athlete).toBeNull();

  await c.post('/api/auth/logout');
  expect((await c.get('/api/auth/me')).status).toBe(401);

  expect((await c.post('/api/auth/login', { email: `someone-${tag}@example.com`, password: 'wrong password!' })).status).toBe(401);
  expect((await c.post('/api/auth/login', { email: `someone-${tag}@example.com`, password: 'correct horse battery' })).status).toBe(200);
  me = await c.get<MeResponse>('/api/auth/me');
  expect(me.status).toBe(200);
});

test('duplicate emails and weak passwords are refused', async () => {
  const a = new Client();
  await a.register(`dup-${tag}@example.com`);
  const b = new Client();
  expect((await b.post('/api/auth/register', { email: `DUP-${tag}@example.com`, password: 'correct horse battery' })).status).toBe(409);
  expect((await b.post('/api/auth/register', { email: 'new@example.com', password: 'short' })).status).toBe(400);
});

test('requests without a session are rejected', async () => {
  const anon = new Client();
  expect((await anon.get('/api/programs/active')).status).toBe(401);
  expect((await anon.post('/api/mutations', {})).status).toBe(401);
});

test('cross-origin writes are refused', async () => {
  const r = await new Client().req('POST', '/api/auth/login', { email: 'x@example.com', password: 'whatever' }, {
    origin: 'https://evil.example',
  });
  expect(r.status).toBe(403);
  expect(r.body).toMatchObject({ error: 'bad_origin' });
});

test('one user cannot read or change another user\'s data', async () => {
  const alice = new Client();
  await alice.onboard();
  const schedule = (await alice.get<ActiveProgramResponse>('/api/programs/active')).body.schedule;
  const first = schedule[0];
  const started = await alice.post<{ id: string }>('/api/sessions/strength', {
    scheduledId: first.id,
    at: new Date().toISOString(),
    performedOn: first.scheduledDate,
  });
  const sessionId = started.body.id;

  const bob = new Client();
  await bob.onboard();
  expect((await bob.get(`/api/scheduled/${first.id}/plan`)).status).toBe(404);
  expect((await bob.get(`/api/sessions/${sessionId}/live`)).status).toBe(404);
  expect(
    (await bob.post('/api/sessions/strength', { scheduledId: first.id, at: new Date().toISOString(), performedOn: first.scheduledDate }))
      .status,
  ).toBe(404);
  expect((await bob.mutate({ type: 'discard', sessionId })).status).toBe(404);
  expect(
    (
      await bob.mutate({
        type: 'startCardio',
        sessionId: newId(),
        scheduledId: first.id,
        name: 'x',
        performedOn: first.scheduledDate,
      })
    ).status,
  ).toBe(404);

  // Alice's session is untouched.
  expect((await alice.live(sessionId)).session.status).toBe('inProgress');
});

test('onboarding twice is refused', async () => {
  const c = new Client();
  await c.onboard();
  const r = await c.post('/api/onboarding', {
    profile: { displayName: 'X', birthYear: null, heightCm: null, experienceLevel: 'beginner', experienceNotes: null, gymDaysPerWeek: 3, cardioBaseline: 'low', currentSport: null, injuryNotes: null, goals: [], preferredUnit: 'kg' },
    initialWeightKg: null,
    today: '2026-10-19',
    program: null,
  });
  expect(r.status).toBe(409);
});
