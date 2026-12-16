import type {
  CardioBlockDocument,
  CardioModality,
  PhaseDocument,
  PrescriptionRole,
  ProgramDocument,
  SessionType,
  TemplateDocument,
  TemplateExerciseDocument,
  WeekRule,
} from '@forge/domain';

/** Pure editing logic of the program editor: reducer, helpers and validation. */

export const MIN_WEEKS = 1;
export const MAX_WEEKS = 52;
export const MAX_TEMPLATES = 20;

// ── State ───────────────────────────────────────────────────────────────────

export interface EditorState {
  doc: ProgramDocument;
  /** Last loaded or saved document, to know whether there is anything to save. */
  baseline: ProgramDocument;
}

export const initEditor = (doc: ProgramDocument): EditorState => ({ doc, baseline: doc });

export const isDirty = (s: EditorState): boolean => s.doc !== s.baseline && JSON.stringify(s.doc) !== JSON.stringify(s.baseline);

export type WeekPatch = Partial<Omit<WeekRule, 'weekNumber' | 'phaseNumber'>>;

export type EditorAction =
  | { type: 'reset'; doc: ProgramDocument }
  /** The server stored [baseline]; edits made while saving stay in the form. */
  | { type: 'saved'; baseline: ProgramDocument }
  | { type: 'general'; patch: Partial<Pick<ProgramDocument, 'name' | 'description' | 'goals'>> }
  | { type: 'duration'; weeks: number }
  | { type: 'phase'; index: number; patch: Partial<Pick<PhaseDocument, 'name' | 'goals'>> }
  | { type: 'phaseEnd'; index: number; endWeek: number }
  | { type: 'addPhase' }
  | { type: 'removePhase'; index: number }
  | { type: 'week'; weekNumber: number; patch: WeekPatch }
  | { type: 'range'; from: number; to: number; patch: WeekPatch }
  | { type: 'addTemplate'; sessionType: SessionType; weekday: number; name?: string }
  | { type: 'duplicateTemplate'; index: number; name?: string }
  | { type: 'removeTemplate'; index: number }
  | { type: 'template'; index: number; patch: Partial<Omit<TemplateDocument, 'id' | 'exercises' | 'cardio'>> }
  | { type: 'addExercise'; template: number; exercise: TemplateExerciseDocument }
  | { type: 'removeExercise'; template: number; index: number }
  | { type: 'moveExercise'; template: number; index: number; direction: -1 | 1 }
  | { type: 'exercise'; template: number; index: number; patch: Partial<TemplateExerciseDocument> }
  | { type: 'addCardio'; template: number }
  | { type: 'removeCardio'; template: number; index: number }
  | { type: 'cardio'; template: number; index: number; patch: Partial<CardioBlockDocument> };

export function editorReducer(state: EditorState, action: EditorAction): EditorState {
  if (action.type === 'reset') return initEditor(action.doc);
  if (action.type === 'saved') return { ...state, baseline: action.baseline };
  const doc = reduceDoc(state.doc, action);
  return doc === state.doc ? state : { ...state, doc };
}

function reduceDoc(doc: ProgramDocument, a: Exclude<EditorAction, { type: 'reset' | 'saved' }>): ProgramDocument {
  switch (a.type) {
    case 'general':
      return { ...doc, ...a.patch };
    case 'duration':
      return setDuration(doc, a.weeks);
    case 'phase':
      return { ...doc, phases: doc.phases.map((p, i) => (i === a.index ? { ...p, ...a.patch } : p)) };
    case 'phaseEnd':
      return setPhaseEnd(doc, a.index, a.endWeek);
    case 'addPhase':
      return addPhase(doc);
    case 'removePhase':
      return removePhase(doc, a.index);
    case 'week':
      return { ...doc, weeks: doc.weeks.map((w) => (w.weekNumber === a.weekNumber ? { ...w, ...a.patch } : w)) };
    case 'range':
      return applyToRange(doc, a.from, a.to, a.patch);
    case 'addTemplate':
      return { ...doc, templates: [...doc.templates, newTemplate(a.sessionType, a.weekday, a.name)] };
    case 'duplicateTemplate': {
      const src = doc.templates[a.index];
      if (!src) return doc;
      const copy: TemplateDocument = {
        ...src,
        id: null,
        name: a.name ?? src.name,
        exercises: src.exercises.map((e) => ({ ...e })),
        cardio: src.cardio.map((c) => ({ ...c })),
      };
      return { ...doc, templates: [...doc.templates.slice(0, a.index + 1), copy, ...doc.templates.slice(a.index + 1)] };
    }
    case 'removeTemplate':
      return { ...doc, templates: doc.templates.filter((_, i) => i !== a.index) };
    case 'template':
      return editTemplate(doc, a.index, (t) => ({ ...t, ...a.patch }));
    case 'addExercise':
      return editTemplate(doc, a.template, (t) => ({ ...t, exercises: [...t.exercises, a.exercise] }));
    case 'removeExercise':
      return editTemplate(doc, a.template, (t) => ({ ...t, exercises: t.exercises.filter((_, i) => i !== a.index) }));
    case 'moveExercise': {
      const to = a.index + a.direction;
      if (to < 0 || to >= (doc.templates[a.template]?.exercises.length ?? 0)) return doc;
      return editTemplate(doc, a.template, (t) => ({ ...t, exercises: moveItem(t.exercises, a.index, a.direction) }));
    }
    case 'exercise':
      return editTemplate(doc, a.template, (t) => ({
        ...t,
        exercises: t.exercises.map((e, i) => (i === a.index ? { ...e, ...a.patch } : e)),
      }));
    case 'addCardio':
      return editTemplate(doc, a.template, (t) => ({ ...t, cardio: [...t.cardio, newCardio(doc.durationWeeks)] }));
    case 'removeCardio':
      return editTemplate(doc, a.template, (t) => ({ ...t, cardio: t.cardio.filter((_, i) => i !== a.index) }));
    case 'cardio':
      return editTemplate(doc, a.template, (t) => ({
        ...t,
        cardio: t.cardio.map((c, i) => (i === a.index ? { ...c, ...a.patch } : c)),
      }));
  }
}

function editTemplate(doc: ProgramDocument, index: number, fn: (t: TemplateDocument) => TemplateDocument): ProgramDocument {
  if (!doc.templates[index]) return doc;
  return { ...doc, templates: doc.templates.map((t, i) => (i === index ? fn(t) : t)) };
}

/** Moves an item one place up (-1) or down (1); out of range returns the same list. */
export function moveItem<T>(list: readonly T[], index: number, direction: -1 | 1): T[] {
  const to = index + direction;
  if (index < 0 || index >= list.length || to < 0 || to >= list.length) return [...list];
  const copy = [...list];
  const [item] = copy.splice(index, 1);
  copy.splice(to, 0, item!);
  return copy;
}

// ── Defaults ────────────────────────────────────────────────────────────────

export function newTemplate(sessionType: SessionType, weekday: number, name = ''): TemplateDocument {
  return {
    id: null,
    name,
    focus: null,
    sessionType,
    weekday,
    estimatedMinutes: sessionType === 'rest' ? null : 45,
    isLegDemanding: false,
    notes: null,
    exercises: [],
    cardio: [],
  };
}

export function newExercise(kind: 'exercise' | 'mobility', id: string, role: PrescriptionRole = 'accessory'): TemplateExerciseDocument {
  const mobility = kind === 'mobility';
  return {
    exerciseId: mobility ? null : id,
    mobilityExerciseId: mobility ? id : null,
    role: mobility ? 'accessory' : role,
    baseSets: mobility ? 1 : 3,
    baseRepsMin: mobility ? null : 8,
    baseRepsMax: mobility ? null : 12,
    durationSeconds: mobility ? 30 : null,
    distanceMeters: null,
    restSeconds: mobility ? null : 90,
    perSide: false,
    fromWeek: null,
    toWeek: null,
    notes: null,
  };
}

export function newCardio(durationWeeks: number): CardioBlockDocument {
  return {
    fromWeek: 1,
    toWeek: Math.max(1, durationWeeks),
    modality: 'walk' as CardioModality,
    description: '',
    targetMinutes: 30,
    warmupMinutes: null,
    cooldownMinutes: null,
    repeats: null,
    workSeconds: null,
    recoverySeconds: null,
  };
}

/** Sessions of these types hold an exercise list. */
export const hasExercises = (type: SessionType) => type === 'strength' || type === 'mobility' || type === 'conditioning';

/**
 * Sessions that may carry cardio blocks. The contract says "conditioning", but
 * the built-in program also puts cardio blocks on strength days, so those are
 * accepted here and the server has the last word.
 */
export const hasCardio = (type: SessionType) => type === 'strength' || type === 'conditioning';

/** Indexes of templates ordered by weekday (stable inside a weekday). */
export function templateOrder(templates: readonly TemplateDocument[]): number[] {
  return templates.map((_, i) => i).sort((a, b) => templates[a]!.weekday - templates[b]!.weekday || a - b);
}

// ── Duration, phases and weeks ──────────────────────────────────────────────

const clampInt = (n: number, min: number, max: number) => Math.min(max, Math.max(min, Math.trunc(n)));

/**
 * Changes the number of weeks. Added weeks copy the last week's rule and join
 * the last phase; removed weeks drop their phases and clamp template ranges.
 */
export function setDuration(doc: ProgramDocument, requested: number): ProgramDocument {
  const n = clampInt(requested, MIN_WEEKS, MAX_WEEKS);
  if (n === doc.durationWeeks && doc.weeks.length === n) return doc;
  const sorted = [...doc.weeks].sort((a, b) => a.weekNumber - b.weekNumber);
  const weeks = sorted.filter((w) => w.weekNumber <= n);
  const last = weeks[weeks.length - 1] ?? defaultWeek(1, 1);
  while (weeks.length < n) weeks.push({ ...last, weekNumber: weeks.length + 1, isDeload: false, notes: null });
  const clampRange = <T extends { fromWeek: number | null; toWeek: number | null }>(x: T): T => ({
    ...x,
    fromWeek: x.fromWeek == null ? null : Math.min(x.fromWeek, n),
    toWeek: x.toWeek == null ? null : Math.min(x.toWeek, n),
  });
  return normalizePhases({
    ...doc,
    durationWeeks: n,
    weeks,
    templates: doc.templates.map((t) => ({
      ...t,
      exercises: t.exercises.map(clampRange),
      cardio: t.cardio.map((c) => ({ ...c, fromWeek: Math.min(c.fromWeek, n), toWeek: Math.min(c.toWeek, n) })),
    })),
  });
}

export function defaultWeek(weekNumber: number, phaseNumber: number): WeekRule {
  return {
    weekNumber,
    phaseNumber,
    mainSetsMin: 3,
    mainSetsMax: 4,
    mainRepsMin: 6,
    mainRepsMax: 10,
    rirMin: 1,
    rirMax: 3,
    accessorySetsCap: 3,
    isDeload: false,
    cardioTargetMinutes: null,
    notes: null,
  };
}

/**
 * Makes phases contiguous from week 1 to durationWeeks (the last phase absorbs
 * any gap, phases past the end are dropped), numbers them 1..n and points each
 * week at its phase.
 */
export function normalizePhases(doc: ProgramDocument): ProgramDocument {
  const n = doc.durationWeeks;
  const src = [...doc.phases].sort((a, b) => a.startWeek - b.startWeek).filter((p) => p.startWeek <= n);
  const phases: PhaseDocument[] = [];
  let start = 1;
  src.forEach((p, i) => {
    if (start > n) return;
    const isLast = i === src.length - 1;
    const end = isLast ? n : clampInt(Math.max(p.endWeek, start), start, n);
    phases.push({ ...p, phaseNumber: phases.length + 1, startWeek: start, endWeek: end });
    start = end + 1;
  });
  if (phases.length === 0) phases.push({ phaseNumber: 1, name: '', goals: [], startWeek: 1, endWeek: n });
  else phases[phases.length - 1] = { ...phases[phases.length - 1]!, endWeek: n };
  const weeks = doc.weeks.map((w) => {
    const phase = phases.find((p) => w.weekNumber >= p.startWeek && w.weekNumber <= p.endWeek) ?? phases[phases.length - 1]!;
    return w.phaseNumber === phase.phaseNumber ? w : { ...w, phaseNumber: phase.phaseNumber };
  });
  return { ...doc, phases, weeks };
}

/** Moves the end of a phase; later phases shift (and shrink to at least one week). */
export function setPhaseEnd(doc: ProgramDocument, index: number, endWeek: number): ProgramDocument {
  const phases = doc.phases.map((p) => ({ ...p }));
  const p = phases[index];
  if (!p) return doc;
  const remaining = phases.length - 1 - index; // phases after this one each need ≥ 1 week
  p.endWeek = clampInt(endWeek, p.startWeek, doc.durationWeeks - remaining);
  let start = p.endWeek + 1;
  for (let i = index + 1; i < phases.length; i++) {
    const q = phases[i]!;
    q.startWeek = start;
    q.endWeek = i === phases.length - 1 ? doc.durationWeeks : Math.max(start, q.endWeek);
    start = q.endWeek + 1;
  }
  return normalizePhases({ ...doc, phases });
}

/** Splits the last phase with more than one week in half. */
export function addPhase(doc: ProgramDocument): ProgramDocument {
  const phases = doc.phases.map((p) => ({ ...p }));
  let i = phases.length - 1;
  while (i >= 0 && phases[i]!.endWeek <= phases[i]!.startWeek) i--;
  if (i < 0) return doc;
  const p = phases[i]!;
  const mid = p.startWeek + Math.floor((p.endWeek - p.startWeek + 1) / 2) - 1;
  const created: PhaseDocument = { phaseNumber: 0, name: '', goals: [], startWeek: mid + 1, endWeek: p.endWeek };
  p.endWeek = mid;
  phases.splice(i + 1, 0, created);
  return normalizePhases({ ...doc, phases });
}

/** Removes a phase; its weeks go to the previous one (or the next when it is the first). */
export function removePhase(doc: ProgramDocument, index: number): ProgramDocument {
  if (doc.phases.length <= 1 || !doc.phases[index]) return doc;
  const phases = doc.phases.filter((_, i) => i !== index).map((p) => ({ ...p }));
  if (index === 0) phases[0]!.startWeek = 1;
  else phases[index - 1]!.endWeek = doc.phases[index]!.endWeek;
  return normalizePhases({ ...doc, phases });
}

/** Applies [patch] to every week in from..to (inclusive, clamped to the program). */
export function applyToRange(doc: ProgramDocument, from: number, to: number, patch: WeekPatch): ProgramDocument {
  const lo = Math.min(from, to);
  const hi = Math.max(from, to);
  return { ...doc, weeks: doc.weeks.map((w) => (w.weekNumber >= lo && w.weekNumber <= hi ? { ...w, ...patch } : w)) };
}

// ── Validation ──────────────────────────────────────────────────────────────

export type IssueSection = 'general' | 'phases' | 'sessions';

export interface ValidationIssue {
  section: IssueSection;
  /** Stable location, e.g. "general.name", "week.3.sets", "template.1.exercise.0.reps". */
  path: string;
  /** Maps to an `editorIssue<Code>` message. */
  code: string;
  values?: Record<string, string | number>;
}

/** Mirrors the server rules (400 invalid_program) so errors show before saving. */
export function validateDocument(doc: ProgramDocument): ValidationIssue[] {
  const out: ValidationIssue[] = [];
  const add = (section: IssueSection, path: string, code: string, values?: ValidationIssue['values']) =>
    out.push({ section, path, code, values });
  const n = doc.durationWeeks;

  if (doc.name.trim() === '') add('general', 'general.name', 'NameRequired');
  if (!Number.isInteger(n) || n < MIN_WEEKS || n > MAX_WEEKS) add('general', 'general.duration', 'DurationRange', { min: MIN_WEEKS, max: MAX_WEEKS });

  // Weeks numbered 1..n exactly once, each pointing at an existing phase.
  const seen = new Set<number>();
  for (const w of doc.weeks) {
    if (w.weekNumber < 1 || w.weekNumber > n || seen.has(w.weekNumber)) add('phases', `week.${w.weekNumber}`, 'WeekNumbers');
    seen.add(w.weekNumber);
    if (!doc.phases.some((p) => p.phaseNumber === w.phaseNumber)) add('phases', `week.${w.weekNumber}`, 'WeekPhase', { week: w.weekNumber });
  }
  for (let i = 1; i <= n; i++) if (!seen.has(i)) add('phases', `week.${i}`, 'WeekMissing', { week: i });

  // Phases contiguous from week 1 to n.
  const phases = [...doc.phases].sort((a, b) => a.startWeek - b.startWeek);
  let expected = 1;
  phases.forEach((p, i) => {
    if (p.name.trim() === '') add('phases', `phase.${i}.name`, 'PhaseNameRequired', { number: i + 1 });
    if (p.startWeek !== expected || p.endWeek < p.startWeek) add('phases', `phase.${i}.range`, 'PhaseRange', { number: i + 1 });
    expected = p.endWeek + 1;
  });
  if (phases.length === 0 || expected !== n + 1) add('phases', 'phases', 'PhasesCover', { weeks: n });

  for (const w of doc.weeks) {
    const base = `week.${w.weekNumber}`;
    const v = { week: w.weekNumber };
    if (w.mainSetsMin < 1 || w.mainSetsMax < 1) add('phases', `${base}.sets`, 'WeekSetsPositive', v);
    else if (w.mainSetsMin > w.mainSetsMax) add('phases', `${base}.sets`, 'WeekSetsOrder', v);
    if (w.mainRepsMin < 1 || w.mainRepsMax < 1) add('phases', `${base}.reps`, 'WeekRepsPositive', v);
    else if (w.mainRepsMin > w.mainRepsMax) add('phases', `${base}.reps`, 'WeekRepsOrder', v);
    if (w.rirMin < 0 || w.rirMax < 0) add('phases', `${base}.rir`, 'WeekRirPositive', v);
    else if (w.rirMin > w.rirMax) add('phases', `${base}.rir`, 'WeekRirOrder', v);
    if (w.accessorySetsCap < 0) add('phases', `${base}.cap`, 'WeekCapPositive', v);
    if (w.cardioTargetMinutes != null && w.cardioTargetMinutes < 0) add('phases', `${base}.cardio`, 'WeekCardioPositive', v);
  }

  if (doc.templates.length < 1) add('sessions', 'templates', 'TemplatesMin');
  if (doc.templates.length > MAX_TEMPLATES) add('sessions', 'templates', 'TemplatesMax', { max: MAX_TEMPLATES });
  doc.templates.forEach((t, ti) => {
    const base = `template.${ti}`;
    const v = { template: t.name.trim() || String(ti + 1) };
    if (t.name.trim() === '') add('sessions', `${base}.name`, 'TemplateNameRequired', { number: ti + 1 });
    if (!Number.isInteger(t.weekday) || t.weekday < 1 || t.weekday > 7) add('sessions', `${base}.weekday`, 'Weekday', v);
    if (t.estimatedMinutes != null && t.estimatedMinutes < 1) add('sessions', `${base}.minutes`, 'MinutesPositive', v);
    if (t.sessionType === 'strength' && t.exercises.length === 0) add('sessions', `${base}.exercises`, 'StrengthNeedsExercise', v);
    if (t.cardio.length > 0 && !hasCardio(t.sessionType)) add('sessions', `${base}.cardio`, 'CardioOnlyConditioning', v);
    t.exercises.forEach((e, ei) => {
      const p = `${base}.exercise.${ei}`;
      const ev = { ...v, number: ei + 1 };
      if ((e.exerciseId == null) === (e.mobilityExerciseId == null)) add('sessions', `${p}.ref`, 'ExerciseRef', ev);
      if (!Number.isInteger(e.baseSets) || e.baseSets < 1) add('sessions', `${p}.sets`, 'ExerciseSets', ev);
      if (e.baseRepsMin != null && e.baseRepsMin < 1) add('sessions', `${p}.reps`, 'ExerciseRepsPositive', ev);
      else if (e.baseRepsMin != null && e.baseRepsMax != null && e.baseRepsMin > e.baseRepsMax) add('sessions', `${p}.reps`, 'ExerciseRepsOrder', ev);
      if (e.fromWeek != null || e.toWeek != null) {
        const from = e.fromWeek ?? 1;
        const to = e.toWeek ?? n;
        if (from < 1 || to > n || from > to) add('sessions', `${p}.weeks`, 'ExerciseWeeks', { ...ev, weeks: n });
      }
    });
    t.cardio.forEach((c, ci) => {
      const p = `${base}.cardio.${ci}`;
      const cv = { ...v, number: ci + 1 };
      if (c.fromWeek < 1 || c.toWeek > n || c.fromWeek > c.toWeek) add('sessions', `${p}.weeks`, 'CardioWeeks', { ...cv, weeks: n });
      if (c.description.trim() === '') add('sessions', `${p}.description`, 'CardioDescription', cv);
    });
  });
  return out;
}

/** Issues grouped by path for inline display. */
export function issuesByPath(issues: readonly ValidationIssue[]): Map<string, ValidationIssue[]> {
  const map = new Map<string, ValidationIssue[]>();
  for (const i of issues) map.set(i.path, [...(map.get(i.path) ?? []), i]);
  return map;
}

/** Parses typed text into an integer (blank → null); NaN is returned as undefined. */
export function parseIntOrNull(text: string): number | null | undefined {
  const s = text.trim();
  if (s === '') return null;
  const n = Number(s.replace(',', '.'));
  return Number.isFinite(n) ? Math.round(n) : undefined;
}
