import type { MeasurementDto } from '@forge/domain';
import { beforeEach, expect, test } from 'vitest';
import { Client, newId } from './helpers.ts';

let c: Client;

beforeEach(async () => {
  c = new Client();
  await c.onboard('2026-10-19'); // onboarding weighs 84 kg on 2026-10-19
});

const list = async (q = '') => (await c.get<MeasurementDto[]>(`/api/athlete/measurements${q}`)).body;

test('weights are listed oldest first and a second weight on a date replaces the first', async () => {
  const a = await c.post<MeasurementDto>('/api/athlete/measurements', { measuredOn: '2026-10-26', weightKg: 83.4 });
  expect(a.status).toBe(201);
  expect(a.body).toMatchObject({ measuredOn: '2026-10-26', weightKg: 83.4 });
  await c.post('/api/athlete/measurements', { measuredOn: '2026-10-12', weightKg: 85 });

  expect((await list()).map((m) => [m.measuredOn, m.weightKg])).toEqual([
    ['2026-10-12', 85],
    ['2026-10-19', 84],
    ['2026-10-26', 83.4],
  ]);

  const again = await c.post<MeasurementDto>('/api/athlete/measurements', { measuredOn: '2026-10-26', weightKg: 82.9 });
  expect(again.status).toBe(201);
  expect(again.body.id).toBe(a.body.id);
  const all = await list();
  expect(all).toHaveLength(3);
  expect(all[2].weightKg).toBe(82.9);

  // Replacing the onboarding weight keeps one row per date as well.
  await c.post('/api/athlete/measurements', { measuredOn: '2026-10-19', weightKg: 83 });
  expect((await list()).filter((m) => m.measuredOn === '2026-10-19')).toHaveLength(1);
});

test('from filters inclusively and latest-weight follows the newest date', async () => {
  await c.post('/api/athlete/measurements', { measuredOn: '2026-10-26', weightKg: 83 });
  await c.post('/api/athlete/measurements', { measuredOn: '2026-10-05', weightKg: 86 });
  expect((await list('?from=2026-10-19')).map((m) => m.measuredOn)).toEqual(['2026-10-19', '2026-10-26']);
  expect((await c.get<MeasurementDto>('/api/athlete/latest-weight')).body).toMatchObject({ measuredOn: '2026-10-26', weightKg: 83 });
  expect((await c.get('/api/athlete/measurements?from=nope')).status).toBe(400);
});

test('weights outside 20-400 kg and malformed bodies are refused', async () => {
  const bad = [
    { measuredOn: '2026-10-26', weightKg: 19.9 },
    { measuredOn: '2026-10-26', weightKg: 400.1 },
    { measuredOn: '2026-10-26', weightKg: '80' },
    { measuredOn: '2026-10-26', weightKg: null },
    { measuredOn: '2026-10-26' },
    { measuredOn: '2026-02-30', weightKg: 80 },
    { weightKg: 80 },
  ];
  for (const body of bad) {
    const r = await c.post<{ error: string }>('/api/athlete/measurements', body);
    expect(r.status, JSON.stringify(body)).toBe(400);
    expect(r.body.error).toBe('invalid_request');
  }
  expect((await c.post('/api/athlete/measurements', { measuredOn: '2026-10-26', weightKg: 20 })).status).toBe(201);
  expect((await c.post('/api/athlete/measurements', { measuredOn: '2026-10-27', weightKg: 400 })).status).toBe(201);
});

test('deleting removes only the own measurement', async () => {
  const mine = (await c.post<MeasurementDto>('/api/athlete/measurements', { measuredOn: '2026-10-26', weightKg: 83 })).body;
  const other = new Client();
  await other.onboard();
  const theirs = (await other.get<MeasurementDto>('/api/athlete/latest-weight')).body;

  expect((await other.del(`/api/athlete/measurements/${mine.id}`)).status).toBe(404);
  expect((await c.del(`/api/athlete/measurements/${theirs.id}`)).status).toBe(404);
  expect((await list()).map((m) => m.id)).toContain(mine.id);

  const r = await c.del(`/api/athlete/measurements/${mine.id}`);
  expect(r.status).toBe(200);
  expect(r.body).toEqual({ ok: true });
  expect((await list()).map((m) => m.id)).not.toContain(mine.id);
  expect((await c.del(`/api/athlete/measurements/${mine.id}`)).status).toBe(404);
  expect((await c.del(`/api/athlete/measurements/${newId()}`)).status).toBe(404);
  expect((await c.del('/api/athlete/measurements/not-a-uuid')).status).toBe(400);
  expect((await other.get<MeasurementDto[]>('/api/athlete/measurements')).body).toHaveLength(1);
});

test('measurements require a signed-in athlete', async () => {
  const anon = new Client();
  expect((await anon.get('/api/athlete/measurements')).status).toBe(401);
  expect((await anon.post('/api/athlete/measurements', { measuredOn: '2026-10-26', weightKg: 80 })).status).toBe(401);
});
