import { buildAthleticPrepProgram, type ProgramDocument } from '@forge/domain';
import { describe, expect, it } from 'vitest';
import {
  editorReducer,
  initEditor,
  isDirty,
  moveItem,
  newExercise,
  templateOrder,
  validateDocument,
  type EditorAction,
} from '../src/screens/programs/editorLogic.ts';

/** The bundled blueprint as an editor document (exercise keys stand in for ids). */
function sample(): ProgramDocument {
  const b = buildAthleticPrepProgram();
  return {
    name: b.name,
    description: b.description,
    goals: b.goals,
    durationWeeks: b.durationWeeks,
    phases: b.phases.map((p) => ({ phaseNumber: p.number, name: p.name, goals: p.goals, startWeek: p.startWeek, endWeek: p.endWeek })),
    weeks: b.weeks,
    templates: b.templates.map((t) => ({
      id: null,
      name: t.name,
      focus: t.focus ?? null,
      sessionType: t.type,
      weekday: t.weekday,
      estimatedMinutes: 45,
      isLegDemanding: t.isLegDemanding ?? false,
      notes: t.notes ?? null,
      exercises: (t.exercises ?? []).map((e) => ({
        exerciseId: e.exerciseKey ?? null,
        mobilityExerciseId: e.mobilityKey ?? null,
        role: e.prescription.role,
        baseSets: e.prescription.baseSets,
        baseRepsMin: e.prescription.baseRepsMin ?? null,
        baseRepsMax: e.prescription.baseRepsMax ?? null,
        durationSeconds: e.prescription.durationSeconds ?? null,
        distanceMeters: e.prescription.distanceMeters ?? null,
        restSeconds: e.prescription.restSeconds ?? null,
        perSide: e.prescription.perSide ?? false,
        fromWeek: e.prescription.fromWeek ?? null,
        toWeek: e.prescription.toWeek ?? null,
        notes: e.notes ?? null,
      })),
      cardio: (t.cardio ?? []).map((c) => ({
        fromWeek: c.fromWeek,
        toWeek: c.toWeek,
        modality: c.modality,
        description: c.description,
        targetMinutes: c.targetMinutes ?? null,
        warmupMinutes: c.warmupMinutes ?? null,
        cooldownMinutes: c.cooldownMinutes ?? null,
        repeats: c.repeats ?? null,
        workSeconds: c.workSeconds ?? null,
        recoverySeconds: c.recoverySeconds ?? null,
      })),
    })),
  };
}

const run = (doc: ProgramDocument, ...actions: EditorAction[]) =>
  actions.reduce(editorReducer, initEditor(doc));

describe('baseline', () => {
  it('the bundled blueprint is valid', () => {
    expect(validateDocument(sample())).toEqual([]);
  });
  it('tracks dirtiness and returns to clean when the edit is undone', () => {
    const doc = sample();
    const s1 = run(doc, { type: 'general', patch: { name: 'x' } });
    expect(isDirty(s1)).toBe(true);
    expect(isDirty(editorReducer(s1, { type: 'general', patch: { name: doc.name } }))).toBe(false);
    expect(isDirty(editorReducer(s1, { type: 'reset', doc: s1.doc }))).toBe(false);
  });
});

describe('duration', () => {
  it('adds weeks copying the last week and extends the last phase', () => {
    const doc = sample();
    const n = doc.durationWeeks;
    const { doc: out } = run(doc, { type: 'duration', weeks: n + 3 });
    expect(out.durationWeeks).toBe(n + 3);
    expect(out.weeks.map((w) => w.weekNumber)).toEqual(Array.from({ length: n + 3 }, (_, i) => i + 1));
    const last = doc.weeks[n - 1]!;
    expect(out.weeks[n + 2]).toMatchObject({ mainSetsMin: last.mainSetsMin, rirMax: last.rirMax, isDeload: false });
    expect(out.phases.at(-1)!.endWeek).toBe(n + 3);
    expect(out.weeks.at(-1)!.phaseNumber).toBe(out.phases.at(-1)!.phaseNumber);
    expect(validateDocument(out)).toEqual([]);
  });
  it('removes weeks, drops phases past the end and clamps template ranges', () => {
    const doc = sample();
    const ci = doc.templates.findIndex((t) => t.sessionType === 'conditioning');
    const withRange = run(doc, { type: 'addCardio', template: ci }, { type: 'cardio', template: ci, index: doc.templates[ci]!.cardio.length, patch: { description: 'x' } }).doc;
    const { doc: out } = run(withRange, { type: 'duration', weeks: 6 });
    expect(out.weeks).toHaveLength(6);
    expect(out.phases.at(-1)!.endWeek).toBe(6);
    expect(out.phases.every((p) => p.startWeek <= 6)).toBe(true);
    for (const t of out.templates) {
      for (const c of t.cardio) expect(c.toWeek).toBeLessThanOrEqual(6);
      for (const e of t.exercises) expect(e.toWeek ?? 1).toBeLessThanOrEqual(6);
    }
    expect(validateDocument(out)).toEqual([]);
  });
  it('clamps to 1..52', () => {
    const doc = sample();
    expect(run(doc, { type: 'duration', weeks: 0 }).doc.durationWeeks).toBe(1);
    expect(run(doc, { type: 'duration', weeks: 500 }).doc.durationWeeks).toBe(52);
  });
});

describe('phases', () => {
  it('moving a phase end shifts the following phases', () => {
    const doc = sample();
    const { doc: out } = run(doc, { type: 'phaseEnd', index: 0, endWeek: doc.phases[0]!.endWeek + 1 });
    expect(out.phases[0]!.endWeek).toBe(doc.phases[0]!.endWeek + 1);
    expect(out.phases[1]!.startWeek).toBe(doc.phases[0]!.endWeek + 2);
    expect(validateDocument(out)).toEqual([]);
  });
  it('split and remove keep the program covered', () => {
    const doc = sample();
    const split = run(doc, { type: 'addPhase' }).doc;
    expect(split.phases).toHaveLength(doc.phases.length + 1);
    expect(split.phases.at(-1)!.endWeek).toBe(doc.durationWeeks);
    const back = run(split, { type: 'removePhase', index: split.phases.length - 1 }).doc;
    expect(back.phases).toHaveLength(doc.phases.length);
    expect(back.phases.at(-1)!.endWeek).toBe(doc.durationWeeks);
    const noFirst = run(doc, { type: 'removePhase', index: 0 }).doc;
    expect(noFirst.phases[0]!.startWeek).toBe(1);
    expect(noFirst.phases[0]!.phaseNumber).toBe(1);
    expect(noFirst.weeks.every((w) => w.phaseNumber >= 1 && w.phaseNumber <= noFirst.phases.length)).toBe(true);
  });
  it('never removes the only phase', () => {
    const doc = run(sample(), { type: 'duration', weeks: 1 }).doc;
    expect(doc.phases).toHaveLength(1);
    expect(run(doc, { type: 'removePhase', index: 0 }).doc.phases).toHaveLength(1);
  });
});

describe('weeks', () => {
  it('applies a patch to a range only', () => {
    const doc = sample();
    const { doc: out } = run(doc, { type: 'range', from: 5, to: 8, patch: { mainSetsMin: 5, mainSetsMax: 5, isDeload: true } });
    for (const w of out.weeks) {
      const inside = w.weekNumber >= 5 && w.weekNumber <= 8;
      if (inside) expect(w).toMatchObject({ mainSetsMin: 5, mainSetsMax: 5, isDeload: true });
      else expect(w).toEqual(doc.weeks[w.weekNumber - 1]);
    }
  });
  it('accepts a reversed range', () => {
    const { doc: out } = run(sample(), { type: 'range', from: 3, to: 2, patch: { rirMin: 0, rirMax: 1 } });
    expect(out.weeks[1]!.rirMax).toBe(1);
    expect(out.weeks[2]!.rirMax).toBe(1);
  });
});

describe('templates', () => {
  it('adds, duplicates (new id, deep copy) and removes', () => {
    const doc = sample();
    const n = doc.templates.length;
    const s1 = run(doc, { type: 'addTemplate', sessionType: 'mobility', weekday: 7, name: 'Movilidad' }).doc;
    expect(s1.templates).toHaveLength(n + 1);
    expect(s1.templates.at(-1)).toMatchObject({ id: null, sessionType: 'mobility', weekday: 7, name: 'Movilidad' });
    const withId = { ...s1, templates: s1.templates.map((t, i) => (i === 0 ? { ...t, id: 'abc' } : t)) };
    const dup = run(withId, { type: 'duplicateTemplate', index: 0, name: 'Copia' }).doc;
    expect(dup.templates[1]).toMatchObject({ id: null, name: 'Copia' });
    expect(dup.templates[1]!.exercises).toEqual(dup.templates[0]!.exercises);
    expect(dup.templates[1]!.exercises[0]).not.toBe(dup.templates[0]!.exercises[0]);
    expect(dup.templates[0]!.id).toBe('abc');
    const removed = run(dup, { type: 'removeTemplate', index: 1 }).doc;
    expect(removed.templates).toHaveLength(n + 1);
  });
  it('orders by weekday, stable', () => {
    const doc = sample();
    const order = templateOrder(doc.templates);
    const days = order.map((i) => doc.templates[i]!.weekday);
    expect(days).toEqual([...days].sort((a, b) => a - b));
  });
});

describe('exercises', () => {
  const doc = sample();
  const ti = doc.templates.findIndex((t) => t.sessionType === 'strength');
  it('moves up and down within bounds', () => {
    const names = (d: ProgramDocument) => d.templates[ti]!.exercises.map((e) => e.exerciseId);
    const before = names(doc);
    const down = run(doc, { type: 'moveExercise', template: ti, index: 0, direction: 1 }).doc;
    expect(names(down).slice(0, 2)).toEqual([before[1], before[0]]);
    const up = run(down, { type: 'moveExercise', template: ti, index: 1, direction: -1 }).doc;
    expect(names(up)).toEqual(before);
    const top = run(doc, { type: 'moveExercise', template: ti, index: 0, direction: -1 });
    expect(top.doc).toBe(doc);
    expect(moveItem([1, 2, 3], 2, 1)).toEqual([1, 2, 3]);
  });
  it('adds and removes exercises, setting exactly one id', () => {
    const e = newExercise('mobility', 'm1');
    expect(e.exerciseId).toBeNull();
    expect(e.mobilityExerciseId).toBe('m1');
    const n = doc.templates[ti]!.exercises.length;
    const added = run(doc, { type: 'addExercise', template: ti, exercise: newExercise('exercise', 'x1', 'primary') }).doc;
    expect(added.templates[ti]!.exercises).toHaveLength(n + 1);
    const removed = run(added, { type: 'removeExercise', template: ti, index: n }).doc;
    expect(removed.templates[ti]!.exercises).toHaveLength(n);
  });
});

describe('validation', () => {
  const codes = (d: ProgramDocument) => validateDocument(d).map((i) => i.code);
  it('flags general problems', () => {
    const doc = sample();
    expect(codes({ ...doc, name: '  ' })).toContain('NameRequired');
  });
  it('flags week rules', () => {
    const doc = sample();
    const bad = run(doc, { type: 'week', weekNumber: 2, patch: { mainSetsMin: 5, mainSetsMax: 3, mainRepsMin: 12, mainRepsMax: 8, rirMin: 4, rirMax: 2 } }).doc;
    const issues = validateDocument(bad);
    expect(issues.map((i) => i.code)).toEqual(expect.arrayContaining(['WeekSetsOrder', 'WeekRepsOrder', 'WeekRirOrder']));
    expect(issues.find((i) => i.code === 'WeekSetsOrder')).toMatchObject({ path: 'week.2.sets', section: 'phases', values: { week: 2 } });
  });
  it('flags phases that do not cover the program', () => {
    const doc = sample();
    const gap = { ...doc, phases: doc.phases.map((p, i) => (i === 0 ? { ...p, endWeek: p.endWeek - 1 } : p)) };
    expect(codes(gap)).toContain('PhaseRange');
    expect(codes({ ...doc, weeks: doc.weeks.slice(1) })).toContain('WeekMissing');
  });
  it('flags template rules', () => {
    const doc = sample();
    expect(codes({ ...doc, templates: [] })).toContain('TemplatesMin');
    const empty = run(doc, { type: 'addTemplate', sessionType: 'strength', weekday: 2, name: 'Vacía' }).doc;
    expect(codes(empty)).toContain('StrengthNeedsExercise');
    const mobility = run(doc, { type: 'addTemplate', sessionType: 'mobility', weekday: 3, name: 'M' }).doc;
    const cardioOnMobility = run(mobility, { type: 'addCardio', template: mobility.templates.length - 1 }).doc;
    expect(codes(cardioOnMobility)).toContain('CardioOnlyConditioning');
    const many = { ...doc, templates: Array.from({ length: 21 }, () => doc.templates[0]!) };
    expect(codes(many)).toContain('TemplatesMax');
  });
  it('flags exercise rules', () => {
    const doc = sample();
    const ti = doc.templates.findIndex((t) => t.sessionType === 'strength');
    const patched = (patch: Partial<ProgramDocument['templates'][number]['exercises'][number]>) =>
      codes(run(doc, { type: 'exercise', template: ti, index: 0, patch }).doc);
    expect(patched({ exerciseId: null, mobilityExerciseId: null })).toContain('ExerciseRef');
    expect(patched({ mobilityExerciseId: 'm' })).toContain('ExerciseRef');
    expect(patched({ baseSets: 0 })).toContain('ExerciseSets');
    expect(patched({ baseRepsMin: 12, baseRepsMax: 8 })).toContain('ExerciseRepsOrder');
    expect(patched({ fromWeek: 9, toWeek: 3 })).toContain('ExerciseWeeks');
    expect(patched({ fromWeek: 1, toWeek: 99 })).toContain('ExerciseWeeks');
    expect(patched({ fromWeek: 2, toWeek: 5 })).toEqual([]);
  });
});
