import { expect, test } from 'vitest';
import { Client, mondayOf, utcDay } from './helpers.ts';
test('science pilot scopes preferences and approvals to athlete, protects review and AI', async () => {
  const a = new Client(),
    b = new Client(),
    path = '/api/science/' + mondayOf(utcDay());
  await a.onboard(utcDay());
  await b.onboard(utcDay());
  const settings = {
    action: 'profile',
    strength: 50,
    hypertrophy: 40,
    power: 10,
    endurance: 0,
    minutes: 45,
    equipment: 'gym',
    preferences: '',
    competitionWeekday: 0,
  };
  expect((await a.post(path, { ...settings, strength: 55 })).status).toBe(400);
  expect((await a.post(path, settings)).status).toBe(200);
  expect((await a.post(path, { action: 'review' })).status).toBe(403);
  expect((await a.post(path, { action: 'chat', question: 'test', locale: 'es' })).status).toBe(403);
  expect((await a.post(path, { action: 'decision', choice: 'hold' })).status).toBe(200);
  expect((await a.get(path)).body).toMatchObject({
    decision: 'hold',
    profile: { strength: 50 },
    papers: expect.arrayContaining([expect.objectContaining({ pmid: '41843416' })]),
  });
  expect((await b.get(path)).body).toMatchObject({ decision: null, profile: null });
  await a.post(path, { action: 'feedback', comment: 'private' });
  expect((await a.get(path)).body).toMatchObject({ feedback: ['private'] });
  expect((await b.get(path)).body).toMatchObject({ feedback: [] });
  await a.post('/api/ai/consent', { consent: true });
  expect((await a.post(path, { action: 'chat', question: 'test', locale: 'es' })).status).toBe(200);
});
