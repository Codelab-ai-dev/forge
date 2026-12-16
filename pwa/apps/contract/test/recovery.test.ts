import type { RecoveryCheckinDto, RecoveryCheckinInput } from '@forge/domain';
import { beforeEach, expect, test } from 'vitest';
import { Client, utcDay } from './helpers.ts';

let c: Client;

beforeEach(async () => {
  c = new Client();
  await c.onboard('2026-10-19');
});

const fresh: RecoveryCheckinInput = {
  sleepHours: 8,
  sleepQuality: 4,
  energy: 4,
  fatigue: 2,
  soreness: 2,
  stress: 2,
  jointDiscomfort: false,
  discomfortLocations: [],
  discomfortAltersMovement: false,
  comments: null,
};
const put = (date: string, patch: Partial<RecoveryCheckinInput> = {}) =>
  c.put<RecoveryCheckinDto>(`/api/recovery/checkins/${date}`, { ...fresh, ...patch });

test('a check-in is stored, assessed and read back', async () => {
  expect((await c.get(`/api/recovery/checkins/2026-11-02`)).body).toBeNull();
  const r = await put('2026-11-02', { sleepHours: 7.46, comments: '  buen día ', discomfortLocations: [' rodilla izquierda ', ''] });
  expect(r.status).toBe(200);
  expect(r.body).toMatchObject({
    date: '2026-11-02',
    sleepHours: 7.5,
    comments: 'buen día',
    discomfortLocations: ['rodilla izquierda'],
    assessedStatus: 'normal',
    assessmentReasons: [],
    decision: null,
    decisionNote: null,
  });
  expect(typeof r.body.id).toBe('string');
  expect(Date.parse(r.body.updatedAt)).not.toBeNaN();
  expect((await c.get<RecoveryCheckinDto>(`/api/recovery/checkins/2026-11-02`)).body).toEqual(r.body);
});

test('statuses and ordered reasons follow the documented rules', async () => {
  const cases: [Partial<RecoveryCheckinInput>, string, string[]][] = [
    [{}, 'normal', []],
    [{ sleepHours: null, sleepQuality: null, energy: null, fatigue: null, soreness: null, stress: null }, 'normal', []],
    [{ sleepHours: 6 }, 'caution', ['shortSleep']],
    [{ sleepHours: 6.5 }, 'normal', []],
    [{ sleepHours: 4.5 }, 'priorityRecovery', ['veryShortSleep']],
    [{ soreness: 7 }, 'caution', ['soreness']],
    [{ soreness: 8 }, 'priorityRecovery', ['severeSoreness']],
    [{ stress: 4, energy: 2 }, 'caution', ['lowEnergy', 'highStress']],
    [{ jointDiscomfort: true }, 'caution', ['jointDiscomfort']],
    [{ jointDiscomfort: true, discomfortAltersMovement: true }, 'priorityRecovery', ['movementLimited', 'jointDiscomfort']],
    [{ sleepQuality: 2, fatigue: 4, stress: 5 }, 'priorityRecovery', ['poorSleepQuality', 'highFatigue', 'highStress']],
    [{ sleepHours: 5.5, soreness: 9 }, 'priorityRecovery', ['severeSoreness', 'shortSleep']],
  ];
  for (const [patch, status, reasons] of cases) {
    const r = await put('2026-11-03', patch);
    expect(r.status, JSON.stringify(patch)).toBe(200);
    expect([r.body.assessedStatus, r.body.assessmentReasons], JSON.stringify(patch)).toEqual([status, reasons]);
  }
});

test('PUT replaces the day; the decision survives only an unchanged assessment', async () => {
  const first = await put('2026-11-04', { sleepHours: 6 });
  expect(first.body.assessedStatus).toBe('caution');
  const decided = await c.post<RecoveryCheckinDto>('/api/recovery/checkins/2026-11-04/decision', { decision: 'modified', note: ' menos carga ' });
  expect(decided.status).toBe(200);
  expect(decided.body).toMatchObject({ decision: 'modified', decisionNote: 'menos carga', assessedStatus: 'caution' });

  const same = await put('2026-11-04', { sleepHours: 6.2, comments: 'otra vez' });
  expect(same.body).toMatchObject({ id: first.body.id, sleepHours: 6.2, decision: 'modified', decisionNote: 'menos carga' });

  const changed = await put('2026-11-04', { sleepHours: 4 });
  expect(changed.body).toMatchObject({ id: first.body.id, assessedStatus: 'priorityRecovery', decision: null, decisionNote: null });
  expect((await c.get<RecoveryCheckinDto[]>('/api/recovery/checkins?from=2026-11-04&to=2026-11-04')).body).toHaveLength(1);

  const cleared = await c.post<RecoveryCheckinDto>('/api/recovery/checkins/2026-11-04/decision', { decision: 'followed', note: '   ' });
  expect(cleared.body).toMatchObject({ decision: 'followed', decisionNote: null });
});

test('a decision needs an existing check-in and a valid body', async () => {
  expect((await c.post('/api/recovery/checkins/2026-11-05/decision', { decision: 'followed', note: null })).status).toBe(404);
  await put('2026-11-05');
  for (const body of [{ decision: 'maybe', note: null }, { note: null }, { decision: 'followed' }, { decision: 'followed', note: 'x'.repeat(501) }]) {
    expect((await c.post('/api/recovery/checkins/2026-11-05/decision', body)).status, JSON.stringify(body)).toBe(400);
  }
  expect((await c.post('/api/recovery/checkins/2026-11-05/decision', { decision: 'ignored', note: 'x'.repeat(500) })).status).toBe(200);
});

test('invalid inputs are refused with invalid_request', async () => {
  const bad: Record<string, unknown>[] = [
    { sleepHours: 24.1 },
    { sleepHours: -1 },
    { sleepQuality: 0 },
    { sleepQuality: 6 },
    { energy: 0 },
    { fatigue: 6 },
    { soreness: 11 },
    { soreness: -1 },
    { soreness: 2.5 },
    { stress: 0 },
    { jointDiscomfort: 'yes' },
    { jointDiscomfort: null },
    { discomfortAltersMovement: null },
    { discomfortLocations: Array.from({ length: 11 }, (_, i) => `l${i}`) },
    { discomfortLocations: ['x'.repeat(41)] },
    { discomfortLocations: null },
    { comments: 'x'.repeat(1001) },
  ];
  for (const patch of bad) {
    const r = await put('2026-11-06', patch);
    expect(r.status, JSON.stringify(patch)).toBe(400);
    expect(r.body).toMatchObject({ error: 'invalid_request' });
  }
  // Every nullable answer must be present, as in the other endpoints.
  const { comments: _c, ...partial } = fresh;
  expect((await c.put('/api/recovery/checkins/2026-11-06', partial)).status).toBe(400);
  expect((await put('2026-11-06', { sleepHours: 24, soreness: 0, discomfortLocations: Array(10).fill('x'.repeat(40)) })).status).toBe(200);
});

test(':date must be a real yyyy-MM-dd', async () => {
  for (const d of ['2026-13-01', '2026-02-30', 'yesterday', '20261101', '2026-1-1']) {
    expect((await c.get(`/api/recovery/checkins/${d}`)).status, d).toBe(400);
    expect((await c.put(`/api/recovery/checkins/${d}`, fresh)).status, d).toBe(400);
    expect((await c.post(`/api/recovery/checkins/${d}/decision`, { decision: 'followed', note: null })).status, d).toBe(400);
  }
  expect((await c.get('/api/recovery/checkins?from=nope')).status).toBe(400);
  expect((await c.get('/api/recovery/checkins?to=2026-99-99')).status).toBe(400);
});

test('listing is newest first, bounded by from/to and defaults to the last 30 days', async () => {
  const recent = [utcDay(-2), utcDay(-1), utcDay(0)];
  for (const d of ['2020-01-01', utcDay(-40), ...recent]) await put(d);

  expect((await c.get<RecoveryCheckinDto[]>('/api/recovery/checkins')).body.map((x) => x.date)).toEqual([...recent].reverse());
  const all = await c.get<RecoveryCheckinDto[]>('/api/recovery/checkins?from=2000-01-01');
  expect(all.body.map((x) => x.date)).toEqual([...recent].reverse().concat([utcDay(-40), '2020-01-01']));
  const ranged = await c.get<RecoveryCheckinDto[]>(`/api/recovery/checkins?from=${utcDay(-1)}&to=${utcDay(-1)}`);
  expect(ranged.body.map((x) => x.date)).toEqual([utcDay(-1)]);
  expect((await c.get<RecoveryCheckinDto[]>('/api/recovery/checkins?from=2030-01-01')).body).toEqual([]);
});

test('check-ins are private to their athlete', async () => {
  await put('2026-11-07', { sleepHours: 4 });
  const other = new Client();
  await other.onboard();
  expect((await other.get('/api/recovery/checkins/2026-11-07')).body).toBeNull();
  expect((await other.get<RecoveryCheckinDto[]>('/api/recovery/checkins?from=2000-01-01')).body).toEqual([]);
  expect((await other.post('/api/recovery/checkins/2026-11-07/decision', { decision: 'ignored', note: null })).status).toBe(404);
  // Their own check-in for the same date is independent.
  const theirs = await other.put<RecoveryCheckinDto>('/api/recovery/checkins/2026-11-07', fresh);
  expect(theirs.body.assessedStatus).toBe('normal');
  expect((await c.get<RecoveryCheckinDto>('/api/recovery/checkins/2026-11-07')).body.assessedStatus).toBe('priorityRecovery');
  expect((await new Client().get('/api/recovery/checkins')).status).toBe(401);
});
