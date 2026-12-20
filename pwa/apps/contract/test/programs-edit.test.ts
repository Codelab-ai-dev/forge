import type {
  ActiveProgramResponse,
  BlueprintSummaryDto,
  ProgramDetailResponse,
  ProgramDocument,
  ProgramDto,
  SaveProgramRequest,
  StartProgramResponse,
} from '@forge/domain';
import { beforeEach, describe, expect, test } from 'vitest';
import { Client, athleteIdOf, linkCoach, makeCoach, newId, sql, startStrength } from './helpers.ts';

const TODAY = '2026-11-02'; // Monday of week 3 for a program started on 2026-10-19

let c: Client;

beforeEach(async () => {
  c = new Client();
  await c.onboard('2026-10-19');
});

async function draft(client: Client, blueprintKey: string): Promise<ProgramDto> {
  const r = await client.post<ProgramDto>('/api/programs/drafts', { blueprintKey });
  expect(r.status).toBe(201);
  return r.body;
}

async function getDoc(client: Client, id: string): Promise<ProgramDocument> {
  const r = await client.get<ProgramDocument>(`/api/programs/${id}/document`);
  expect(r.status).toBe(200);
  return r.body;
}

const save = (client: Client, id: string, document: ProgramDocument, today = TODAY) =>
  client.put<ProgramDetailResponse>(`/api/programs/${id}/document`, { document, today } satisfies SaveProgramRequest);

async function activeSchedule(client: Client) {
  const { body } = await client.get<ActiveProgramResponse>('/api/programs/active');
  return body;
}

async function activeProgramId(client: Client): Promise<string> {
  return (await activeSchedule(client)).program.id;
}

/** Same document with template ids removed, to compare copies. */
const withoutIds = (d: ProgramDocument) => ({ ...d, templates: d.templates.map((t) => ({ ...t, id: null })) });

describe('blueprints and drafts', () => {
  test('lists the built-in programs', async () => {
    const r = await c.get<BlueprintSummaryDto[]>('/api/programs/blueprints');
    expect(r.status).toBe(200);
    expect(r.body).toHaveLength(3);
    const byKey = Object.fromEntries(r.body.map((b) => [b.key, b]));
    expect(byKey['athletic_prep_16w']).toMatchObject({ durationWeeks: 16, strengthDaysPerWeek: 4 });
    expect(byKey['full-body-3d']).toMatchObject({ durationWeeks: 12, strengthDaysPerWeek: 3 });
    expect(byKey['upper-lower-4d']).toMatchObject({ durationWeeks: 12, strengthDaysPerWeek: 4 });
    expect(byKey['full-body-3d']!.goals.length).toBeGreaterThan(0);
    expect((await new Client().get('/api/programs/blueprints')).status).toBe(401);
  });

  test('a draft is not scheduled and starts later with the existing endpoint', async () => {
    const p = await draft(c, 'full-body-3d');
    expect(p).toMatchObject({ status: 'draft', startDate: null, durationWeeks: 12, name: 'Full body 3 días' });
    expect((await c.post('/api/programs/drafts', { blueprintKey: 'nope' })).status).toBe(400);

    const before = await activeSchedule(c);
    const r = await c.post<StartProgramResponse>(`/api/programs/${p.id}/start`, { start: '2026-12-07' });
    expect(r.status).toBe(200);
    const after = await activeSchedule(c);
    expect(after.program.id).toBe(p.id);
    expect(after.schedule.map((s) => s.scheduledDate).slice(0, 3)).toEqual(['2026-12-07', '2026-12-09', '2026-12-11']);
    expect(after.schedule).toHaveLength(36);
    const paused = await c.get<ProgramDto[]>('/api/programs');
    expect(paused.body.find((x) => x.id === before.program.id)!.status).toBe('paused');
  });

  test('every built-in blueprint round-trips through PUT unchanged', async () => {
    const keys = (await c.get<BlueprintSummaryDto[]>('/api/programs/blueprints')).body.map((b) => b.key);
    expect(keys.length).toBeGreaterThanOrEqual(3);
    for (const key of keys) await roundTrip(key);
  });

  async function roundTrip(key: string) {
    const p = await draft(c, key);
    const doc = await getDoc(c, p.id);
    expect(doc.templates.length).toBeGreaterThan(0);
    expect(doc.templates.every((t) => t.id)).toBe(true);
    const r = await save(c, p.id, doc);
    expect(r.status).toBe(200);
    expect(r.body.program.id).toBe(p.id);
    expect(r.body.weeks).toHaveLength(doc.durationWeeks);
    expect(await getDoc(c, p.id)).toEqual(doc);
  }
});

describe('document validation', () => {
  let id: string;
  let doc: ProgramDocument;
  beforeEach(async () => {
    id = (await draft(c, 'full-body-3d')).id;
    doc = await getDoc(c, id);
  });

  async function rejects(mutate: (d: ProgramDocument) => void, message: RegExp) {
    const d = structuredClone(doc);
    mutate(d);
    const r = await save(c, id, d);
    expect(r.status).toBe(400);
    expect(r.body).toMatchObject({ error: 'invalid_program' });
    expect((r.body as unknown as { message: string }).message).toMatch(message);
    // A structured, localizable issue accompanies every rejection.
    const issue = (r.body as unknown as { issue?: { code: string; params: Record<string, unknown> } }).issue;
    expect(issue?.code).toMatch(/^[a-z][A-Za-z]+$/);
    expect(typeof issue?.params).toBe('object');
    expect(await getDoc(c, id)).toEqual(doc); // nothing was written
  }

  test('week gap', () => rejects((d) => void d.weeks.splice(4, 1), /Week 5 is missing/));
  test('duplicate week', () => rejects((d) => void (d.weeks[3]!.weekNumber = 3), /more than once/));
  test('week with unknown phase', () => rejects((d) => void (d.weeks[0]!.phaseNumber = 9), /phase 9/));
  test('phases that do not cover the program', () => rejects((d) => void (d.phases[2]!.endWeek = 11), /not covered/));
  test('overlapping phases', () => rejects((d) => void (d.phases[1]!.startWeek = 4), /overlaps/));
  test('weekday out of range', () => rejects((d) => void (d.templates[0]!.weekday = 8), /weekday/));
  test('no templates', () => rejects((d) => void (d.templates = []), /1 to 20/));
  test('unknown exercise id', () =>
    rejects((d) => void (d.templates[0]!.exercises[0]!.exerciseId = newId()), /Unknown exercise id/));
  test('both exercise ids set', () =>
    rejects((d) => {
      const e = d.templates[0]!.exercises[0]!;
      e.mobilityExerciseId = e.exerciseId;
    }, /exactly one/));
  test('fromWeek after toWeek', () =>
    rejects((d) => {
      const e = d.templates[0]!.exercises[0]!;
      e.fromWeek = 5;
      e.toWeek = 2;
    }, /fromWeek/));
  test('strength template without exercises', () => rejects((d) => void (d.templates[1]!.exercises = []), /at least one exercise/));
  test('cardio block on a mobility template', () =>
    rejects((d) => {
      const t = d.templates[0]!;
      t.sessionType = 'mobility';
      t.exercises = [];
      t.cardio = [{ fromWeek: 1, toWeek: 2, modality: 'walk', description: 'x', targetMinutes: 10, warmupMinutes: null, cooldownMinutes: null, repeats: null, workSeconds: null, recoverySeconds: null }];
    }, /cardio/));
  test('template id of another program', async () => {
    const other = await draft(c, 'upper-lower-4d');
    const otherDoc = await getDoc(c, other.id);
    await rejects((d) => void (d.templates[0]!.id = otherDoc.templates[0]!.id), /does not belong/);
  });
  test('malformed body', async () => {
    expect((await c.put(`/api/programs/${id}/document`, { today: TODAY })).status).toBe(400);
    expect((await c.put(`/api/programs/${id}/document`, { document: doc, today: 'tomorrow' })).status).toBe(400);
  });
});

describe('editing', () => {
  test('edits fields, phases, templates and exercises', async () => {
    const p = await draft(c, 'full-body-3d');
    const doc = await getDoc(c, p.id);
    doc.name = '  Mi bloque  ';
    doc.description = null;
    doc.goals = ['Fuerza'];
    doc.templates = [doc.templates[2]!, doc.templates[0]!]; // drop B, reorder
    doc.templates[0]!.weekday = 2;
    doc.templates[0]!.estimatedMinutes = 55;
    doc.templates[0]!.exercises.reverse();
    doc.templates.push({
      id: null, name: 'Cardio', focus: null, sessionType: 'conditioning', weekday: 6, estimatedMinutes: null,
      isLegDemanding: false, notes: null, exercises: [],
      cardio: [{ fromWeek: 1, toWeek: 12, modality: 'bike', description: 'Suave', targetMinutes: 30, warmupMinutes: null, cooldownMinutes: null, repeats: null, workSeconds: null, recoverySeconds: null }],
    });
    const r = await save(c, p.id, doc);
    expect(r.status).toBe(200);
    expect(r.body.program).toMatchObject({ name: 'Mi bloque', description: null, goals: ['Fuerza'] });
    const back = await getDoc(c, p.id);
    expect(back.name).toBe('Mi bloque');
    expect(back.templates.map((t) => t.name)).toEqual(['Full body C', 'Full body A', 'Cardio']);
    expect(back.templates[0]!.weekday).toBe(2);
    expect(back.templates[0]!.estimatedMinutes).toBe(55);
    expect(back.templates[0]!.exercises.map((e) => e.exerciseId)).toEqual(doc.templates[0]!.exercises.map((e) => e.exerciseId));
    expect(back.templates[2]!.id).toBeTruthy();
    expect(back.templates[2]!.cardio).toHaveLength(1);
  });

  test('changing an active program regenerates only the future pending sessions', async () => {
    const programId = await activeProgramId(c);
    const doc = await getDoc(c, programId);
    const before = (await activeSchedule(c)).schedule;
    expect(before).toHaveLength(96);

    // Week 3 Lower Body A (Monday, today) is started: it must keep its row.
    const startedId = await startStrength(c, 'Lower Body A', 3, TODAY);
    const started = (await activeSchedule(c)).schedule.find((s) => s.weekNumber === 3 && s.nameSnapshot === 'Lower Body A')!;
    expect(started.status).toBe('inProgress');
    expect(startedId).toBeTruthy();
    // A past session, completed by being started earlier (week 1).
    const past = before.filter((s) => s.scheduledDate < TODAY);

    const removed = doc.templates.find((t) => t.name === 'Upper Body B')!;
    doc.templates = doc.templates.filter((t) => t.id !== removed.id);
    doc.templates.push({
      id: null, name: 'Extra domingo', focus: null, sessionType: 'conditioning', weekday: 7, estimatedMinutes: null,
      isLegDemanding: false, notes: null, exercises: [],
      cardio: [{ fromWeek: 1, toWeek: 16, modality: 'walk', description: 'Caminata', targetMinutes: 30, warmupMinutes: null, cooldownMinutes: null, repeats: null, workSeconds: null, recoverySeconds: null }],
    });
    const r = await save(c, programId, doc);
    expect(r.status).toBe(200);

    const after = (await activeSchedule(c)).schedule;
    const afterById = new Map(after.map((s) => [s.id, s]));
    // Past rows and the started one keep their ids (even the removed template's past ones).
    for (const s of past) expect(afterById.get(s.id), s.nameSnapshot).toMatchObject({ scheduledDate: s.scheduledDate });
    expect(afterById.get(started.id)).toMatchObject({ status: 'inProgress', templateId: started.templateId });
    expect(afterById.get(past.find((s) => s.nameSnapshot === 'Upper Body B')!.id)!.templateId).toBeNull();
    // The removed template has no future sessions.
    expect(after.filter((s) => s.nameSnapshot === 'Upper Body B' && s.scheduledDate >= TODAY)).toEqual([]);
    // The new template appears in the future only: weeks 3..16, Sundays.
    const extra = after.filter((s) => s.nameSnapshot === 'Extra domingo');
    expect(extra).toHaveLength(14);
    expect(extra.every((s) => s.scheduledDate >= TODAY && s.status === 'scheduled')).toBe(true);
    expect(extra[0]).toMatchObject({ weekNumber: 3, scheduledDate: '2026-11-08' });
    // Everything else that is pending is still there: 6 templates -> 5 + the new one.
    const futureLowerA = after.filter((s) => s.nameSnapshot === 'Lower Body A' && s.scheduledDate >= TODAY);
    expect(futureLowerA).toHaveLength(14); // weeks 3..16
    expect(after).toHaveLength(past.length + 14 * 5 + 14);
    // Rows whose date is today or later and were pending got new ids.
    const oldPendingIds = new Set(before.filter((s) => s.scheduledDate >= TODAY && s.id !== started.id).map((s) => s.id));
    expect(after.filter((s) => oldPendingIds.has(s.id))).toEqual([]);
  });

  test('changing durationWeeks moves the end of the cycle', async () => {
    const p = await draft(c, 'full-body-3d');
    expect((await c.post(`/api/programs/${p.id}/start`, { start: '2026-10-19' })).status).toBe(200);
    expect((await activeSchedule(c)).schedule).toHaveLength(36);

    const doc = await getDoc(c, p.id);
    const extend = structuredClone(doc);
    extend.durationWeeks = 14;
    extend.phases[2]!.endWeek = 14;
    for (const w of [13, 14]) extend.weeks.push({ ...extend.weeks[10]!, weekNumber: w, phaseNumber: 3, isDeload: false });
    let r = await save(c, p.id, extend);
    expect(r.status).toBe(200);
    expect(r.body.program.durationWeeks).toBe(14);
    let schedule = (await activeSchedule(c)).schedule;
    expect(schedule).toHaveLength(42);
    expect(schedule.at(-1)).toMatchObject({ weekNumber: 14, scheduledDate: '2027-01-22' });

    const shrink = structuredClone(doc);
    shrink.durationWeeks = 10;
    shrink.phases[2]!.endWeek = 10;
    shrink.weeks = shrink.weeks.slice(0, 10);
    for (const t of shrink.templates) for (const e of t.exercises) if (e.toWeek && e.toWeek > 10) e.toWeek = 10;
    r = await save(c, p.id, shrink);
    expect(r.status).toBe(200);
    schedule = (await activeSchedule(c)).schedule;
    expect(Math.max(...schedule.map((s) => s.weekNumber))).toBe(10);
    expect(schedule).toHaveLength(30);
  });

  test('editing a paused or draft program leaves calendars alone', async () => {
    const before = (await activeSchedule(c)).schedule;
    const p = await draft(c, 'upper-lower-4d');
    const doc = await getDoc(c, p.id);
    doc.templates[0]!.weekday = 3;
    expect((await save(c, p.id, doc)).status).toBe(200);
    expect((await activeSchedule(c)).schedule.map((s) => s.id)).toEqual(before.map((s) => s.id));
  });
});

describe('duplicate and archive', () => {
  test('duplicate makes an independent draft copy', async () => {
    const activeId = await activeProgramId(c);
    const r = await c.post<ProgramDto>(`/api/programs/${activeId}/duplicate`, { name: 'Copia' });
    expect(r.status).toBe(201);
    expect(r.body).toMatchObject({ name: 'Copia', status: 'draft', startDate: null, cycle: 1 });
    expect(r.body.id).not.toBe(activeId);
    const original = await getDoc(c, activeId);
    const copy = await getDoc(c, r.body.id);
    expect(withoutIds(copy)).toEqual(withoutIds({ ...original, name: 'Copia' }));
    const ids = new Set(original.templates.map((t) => t.id));
    expect(copy.templates.every((t) => t.id && !ids.has(t.id))).toBe(true);
    expect((await c.post(`/api/programs/${activeId}/duplicate`, { name: '' })).status).toBe(400);
    // The copy is listed with the athlete's programs.
    expect((await c.get<ProgramDto[]>('/api/programs')).body.map((p) => p.id)).toContain(r.body.id);
  });

  test('archive: 409 for the active program, otherwise archived', async () => {
    const activeId = await activeProgramId(c);
    const r = await c.post(`/api/programs/${activeId}/archive`);
    expect(r.status).toBe(409);
    expect(r.body).toMatchObject({ error: 'program_active' });
    const p = await draft(c, 'full-body-3d');
    const a = await c.post<ProgramDto>(`/api/programs/${p.id}/archive`);
    expect(a.status).toBe(200);
    expect(a.body).toMatchObject({ id: p.id, status: 'archived' });
    expect((await c.get<ProgramDto[]>('/api/programs')).body.find((x) => x.id === p.id)!.status).toBe('archived');
  });

  test('delete: only a draft that was never started', async () => {
    const p = await draft(c, 'full-body-3d');
    expect((await c.del(`/api/programs/${p.id}`)).status).toBe(200);
    expect((await c.get(`/api/programs/${p.id}/document`)).status).toBe(404);
    expect((await c.get<ProgramDto[]>('/api/programs')).body.map((x) => x.id)).not.toContain(p.id);
    const active = await c.del(`/api/programs/${await activeProgramId(c)}`);
    expect(active.status).toBe(409);
    expect(active.body).toMatchObject({ error: 'program_not_draft' });
    // Paused after being started: archived, never deleted.
    const q = await draft(c, 'full-body-3d');
    const old = await activeProgramId(c);
    expect((await c.post(`/api/programs/${q.id}/start`, { start: '2026-10-19' })).status).toBe(200);
    expect((await c.del(`/api/programs/${old}`)).status).toBe(409);
    expect((await c.del(`/api/programs/${newId()}`)).status).toBe(404);
  });

  test("another athlete cannot read or change someone else's program", async () => {
    const id = await activeProgramId(c);
    const doc = await getDoc(c, id);
    const other = new Client();
    await other.onboard('2026-10-19');
    expect((await other.get(`/api/programs/${id}/document`)).status).toBe(404);
    expect((await save(other, id, doc)).status).toBe(404);
    expect((await other.post(`/api/programs/${id}/duplicate`, { name: 'x' })).status).toBe(404);
    expect((await other.post(`/api/programs/${id}/archive`)).status).toBe(404);
    expect((await other.del(`/api/programs/${id}`)).status).toBe(404);
    expect((await c.get(`/api/programs/${newId()}/document`)).status).toBe(404);
    expect((await new Client().get(`/api/programs/${id}/document`)).status).toBe(401);
  });
});

describe('coach library', () => {
  test('requires the coach area', async () => {
    expect((await c.get('/api/coach/programs')).status).toBe(403);
    const r = await c.post('/api/coach/programs', { blueprintKey: 'full-body-3d' });
    expect(r.status).toBe(403);
    expect(r.body).toMatchObject({ error: 'not_coach' });
  });

  test('create from a blueprint or a readable program, list, edit, archive', async () => {
    await makeCoach(c);
    expect((await c.get<ProgramDto[]>('/api/coach/programs')).body).toEqual([]);

    const a = await c.post<ProgramDto>('/api/coach/programs', { blueprintKey: 'upper-lower-4d' });
    expect(a.status).toBe(201);
    expect(a.body).toMatchObject({ status: 'draft', startDate: null, name: 'Torso / Pierna 4 días' });
    const own = await activeProgramId(c);
    const b = await c.post<ProgramDto>('/api/coach/programs', { fromProgramId: own });
    expect(b.status).toBe(201);
    expect(withoutIds(await getDoc(c, b.body.id))).toEqual(withoutIds(await getDoc(c, own)));

    expect((await c.post('/api/coach/programs', {})).status).toBe(400);
    expect((await c.post('/api/coach/programs', { blueprintKey: 'full-body-3d', fromProgramId: own })).status).toBe(400);
    expect((await c.post('/api/coach/programs', { blueprintKey: 'nope' })).status).toBe(400);
    expect((await c.post('/api/coach/programs', { fromProgramId: newId() })).status).toBe(404);

    const list = (await c.get<ProgramDto[]>('/api/coach/programs')).body;
    expect(list.map((p) => p.id)).toEqual([b.body.id, a.body.id]); // newest first
    // The athlete's own list does not include library programs.
    expect((await c.get<ProgramDto[]>('/api/programs')).body.map((p) => p.id)).not.toContain(a.body.id);

    // The owner edits a library program; nobody else sees it.
    const doc = await getDoc(c, a.body.id);
    doc.name = 'Biblioteca';
    expect((await save(c, a.body.id, doc)).status).toBe(200);
    const stranger = new Client();
    await stranger.onboard('2026-10-19');
    await makeCoach(stranger);
    expect((await stranger.get(`/api/programs/${a.body.id}/document`)).status).toBe(404);
    expect((await stranger.post('/api/coach/programs', { fromProgramId: a.body.id })).status).toBe(404);

    const dup = await c.post<ProgramDto>(`/api/programs/${a.body.id}/duplicate`, { name: 'Biblioteca 2' });
    expect(dup.status).toBe(201);
    expect((await c.get<ProgramDto[]>('/api/coach/programs')).body.map((p) => p.name)).toContain('Biblioteca 2');
    expect((await c.post(`/api/programs/${dup.body.id}/archive`)).status).toBe(200);
    expect((await c.get<ProgramDto[]>('/api/coach/programs')).body.map((p) => p.id)).not.toContain(dup.body.id);
  });

  test('a coach can copy a linked athlete\'s program but not an unlinked one', async () => {
    await makeCoach(c);
    const athlete = new Client();
    await athlete.onboard('2026-10-19');
    const theirs = await activeProgramId(athlete);
    expect((await c.post('/api/coach/programs', { fromProgramId: theirs })).status).toBe(404);
    await linkCoach(c, athlete);
    const r = await c.post<ProgramDto>('/api/coach/programs', { fromProgramId: theirs });
    expect(r.status).toBe(201);
  });

  test('assign copies the library program to a linked athlete and starts it', async () => {
    await makeCoach(c);
    const athlete = new Client();
    await athlete.onboard('2026-10-19');
    const athleteId = await athleteIdOf(athlete);
    const library = (await c.post<ProgramDto>('/api/coach/programs', { blueprintKey: 'full-body-3d' })).body;
    const previous = await activeProgramId(athlete);

    const body = { programId: library.id, start: '2026-12-07' };
    expect((await c.post(`/api/coach/athletes/${athleteId}/assign`, body)).status).toBe(404); // not linked
    await linkCoach(c, athlete);
    expect((await athlete.post(`/api/coach/athletes/${athleteId}/assign`, body)).status).toBe(403);
    expect((await c.post(`/api/coach/athletes/${athleteId}/assign`, { ...body, programId: newId() })).status).toBe(404);
    expect((await c.post(`/api/coach/athletes/${athleteId}/assign`, { ...body, programId: previous })).status).toBe(404);
    expect((await c.post(`/api/coach/athletes/${newId()}/assign`, body)).status).toBe(404);
    expect((await c.post(`/api/coach/athletes/${athleteId}/assign`, { ...body, start: 'x' })).status).toBe(400);

    const r = await c.post<StartProgramResponse>(`/api/coach/athletes/${athleteId}/assign`, body);
    expect(r.status).toBeLessThan(300);
    expect(r.body.program).toMatchObject({ status: 'active', startDate: '2026-12-07', name: 'Full body 3 días' });
    expect(r.body.program.id).not.toBe(library.id);
    const [row] = await sql<{ source: string; by: string; athlete: string }[]>`
      select source_program_id as source, assigned_by_user_id as by, athlete_id as athlete
      from training_programs where id = ${r.body.program.id}`;
    expect(row).toMatchObject({ source: library.id, athlete: athleteId });
    expect(row!.by).toBeTruthy();

    const mine = (await athlete.get<ProgramDto[]>('/api/programs')).body;
    expect(mine.find((p) => p.id === previous)!.status).toBe('paused');
    const active = await activeSchedule(athlete);
    expect(active.program.id).toBe(r.body.program.id);
    expect(active.schedule).toHaveLength(36);
    expect(withoutIds(await getDoc(athlete, r.body.program.id))).toEqual(withoutIds(await getDoc(c, library.id)));
    // The library program is untouched and still listed.
    expect((await c.get<ProgramDto[]>('/api/coach/programs')).body.map((p) => p.id)).toEqual([library.id]);
  });

  test('a linked coach reads the athlete document with X-Forge-Athlete but cannot write', async () => {
    await makeCoach(c);
    const athlete = new Client();
    await athlete.onboard('2026-10-19');
    const athleteId = await athleteIdOf(athlete);
    const id = await activeProgramId(athlete);
    const header = { 'X-Forge-Athlete': athleteId };
    expect((await c.req('GET', `/api/programs/${id}/document`, undefined, header)).status).toBe(404); // not linked yet
    await linkCoach(c, athlete);
    const r = await c.req<ProgramDocument>('GET', `/api/programs/${id}/document`, undefined, header);
    expect(r.status).toBe(200);
    expect(r.body).toEqual(await getDoc(athlete, id));
    const w = await c.req('PUT', `/api/programs/${id}/document`, { document: r.body, today: TODAY }, header);
    expect(w.status).toBe(403);
  });
});
