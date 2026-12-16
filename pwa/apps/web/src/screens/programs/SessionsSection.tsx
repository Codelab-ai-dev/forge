import {
  CardioModalities,
  PrescriptionRoles,
  SessionTypes,
  type CardioBlockDocument,
  type ProgramDocument,
  type SessionType,
  type TemplateDocument,
  type TemplateExerciseDocument,
} from '@forge/domain';
import { ArrowDown, ArrowUp, ChevronDown, ChevronUp, Copy, Plus, Trash2, TriangleAlert } from 'lucide-react';
import { useMemo, useState, type Dispatch } from 'react';
import { useExercises, useMobility } from '../../api/queries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { label } from '../../i18n/labels.ts';
import { ConfirmDialog, Dialog, StatusPill } from '../../ui/components.tsx';
import {
  MAX_TEMPLATES,
  hasCardio,
  hasExercises,
  newExercise,
  templateOrder,
  type EditorAction,
  type ValidationIssue,
} from './editorLogic.ts';
import { ExercisePicker } from './ExercisePicker.tsx';
import { CheckField, Issues, NumField, SelectField, TextField } from './fields.tsx';

type Props = {
  doc: ProgramDocument;
  dispatch: Dispatch<EditorAction>;
  issues: Map<string, ValidationIssue[]>;
};

/** Weekday names from a known Monday (2024-01-01), so they follow the UI language. */
export function useWeekdayNames() {
  const { locale } = useI18n();
  return useMemo(() => {
    const long = new Intl.DateTimeFormat(locale, { weekday: 'long' });
    const cap = (s: string) => s.charAt(0).toUpperCase() + s.slice(1);
    return Array.from({ length: 7 }, (_, i) => cap(long.format(new Date(2024, 0, 1 + i))));
  }, [locale]);
}

const typeTone = (t: SessionType) => (t === 'strength' ? 'accent' : t === 'rest' ? 'muted' : 'warning');

export function SessionsSection({ doc, dispatch, issues }: Props) {
  const i18n = useI18n();
  const { t } = i18n;
  const days = useWeekdayNames();
  const [open, setOpen] = useState<number | null>(null);
  const [adding, setAdding] = useState(false);
  const [removing, setRemoving] = useState<number | null>(null);
  const order = templateOrder(doc.templates);

  return (
    <div className="stack-lg">
      <Issues issues={issues.get('templates')} />
      {doc.templates.length === 0 ? <p className="muted">{t('editorNoTemplates')}</p> : null}
      <ul className="stack" style={{ listStyle: 'none', padding: 0, margin: 0 }}>
        {order.map((ti, pos) => {
          const tpl = doc.templates[ti]!;
          const expanded = open === ti;
          const bad = [...issues.keys()].some((k) => k.startsWith(`template.${ti}.`));
          const newDay = pos === 0 || doc.templates[order[pos - 1]!]!.weekday !== tpl.weekday;
          return (
            <li key={ti}>
              {newDay ? <h3 className="overline pe-day">{days[tpl.weekday - 1] ?? '—'}</h3> : null}
              <section className="card pe-template">
                <button type="button" className="pe-template-head" aria-expanded={expanded} onClick={() => setOpen(expanded ? null : ti)}>
                  <span className="grow">
                    <span className="title-md" style={{ display: 'block' }}>{tpl.name.trim() || t('editorUnnamed')}</span>
                    <span className="muted body-sm">
                      {[
                        tpl.exercises.length > 0 ? t('editorExerciseCount', { count: tpl.exercises.length }) : null,
                        tpl.estimatedMinutes != null ? `${tpl.estimatedMinutes} ${t('unitMinutes')}` : null,
                        tpl.focus,
                      ]
                        .filter(Boolean)
                        .join(' · ')}
                    </span>
                  </span>
                  <StatusPill tone={typeTone(tpl.sessionType)}>{label(i18n, 'sessionType', tpl.sessionType)}</StatusPill>
                  {bad ? <TriangleAlert size={18} aria-label={t('editorHasErrors')} className="tone-error" /> : null}
                  {expanded ? <ChevronUp size={18} aria-hidden /> : <ChevronDown size={18} aria-hidden />}
                </button>
                {expanded ? (
                  <TemplateEditor
                    index={ti}
                    tpl={tpl}
                    doc={doc}
                    dispatch={dispatch}
                    issues={issues}
                    days={days}
                    onDuplicate={() => {
                      dispatch({ type: 'duplicateTemplate', index: ti, name: t('editorCopyName', { name: tpl.name }) });
                      setOpen(ti + 1);
                    }}
                    onRemove={() => setRemoving(ti)}
                  />
                ) : null}
              </section>
            </li>
          );
        })}
      </ul>
      <div>
        <button type="button" className="btn btn-outlined" disabled={doc.templates.length >= MAX_TEMPLATES} onClick={() => setAdding(true)}>
          <Plus size={20} aria-hidden />
          {t('editorTemplateAdd')}
        </button>
      </div>
      {adding ? (
        <AddTemplateSheet
          days={days}
          onClose={() => setAdding(false)}
          onAdd={(sessionType, weekday, name) => {
            dispatch({ type: 'addTemplate', sessionType, weekday, name });
            setOpen(doc.templates.length);
            setAdding(false);
          }}
        />
      ) : null}
      <ConfirmDialog
        open={removing != null}
        title={t('editorTemplateRemove')}
        body={t('editorTemplateRemoveBody', { name: removing != null ? doc.templates[removing]?.name ?? '' : '' })}
        confirmLabel={t('editorTemplateRemove')}
        danger
        onCancel={() => setRemoving(null)}
        onConfirm={() => {
          if (removing != null) dispatch({ type: 'removeTemplate', index: removing });
          setRemoving(null);
          setOpen(null);
        }}
      />
    </div>
  );
}

function AddTemplateSheet({ days, onAdd, onClose }: { days: string[]; onAdd: (type: SessionType, weekday: number, name: string) => void; onClose: () => void }) {
  const i18n = useI18n();
  const { t } = i18n;
  const [type, setType] = useState<SessionType>('strength');
  const [weekday, setWeekday] = useState(1);
  const [name, setName] = useState('');
  return (
    <Dialog
      open
      sheet
      onClose={onClose}
      title={t('editorTemplateAdd')}
      actions={
        <>
          <button type="button" className="btn btn-text" onClick={onClose}>{t('actionCancel')}</button>
          <button type="button" className="btn btn-filled" onClick={() => onAdd(type, weekday, name.trim() || label(i18n, 'sessionType', type))}>
            {t('editorTemplateAdd')}
          </button>
        </>
      }
    >
      <div className="stack-lg">
        <TextField label={t('editorTemplateName')} value={name} onChange={setName} placeholder={label(i18n, 'sessionType', type)} />
        <SelectField label={t('editorTemplateType')} value={type} onChange={setType} options={SessionTypes.map((v) => ({ value: v, label: label(i18n, 'sessionType', v) }))} />
        <SelectField label={t('editorTemplateWeekday')} value={weekday} onChange={setWeekday} options={days.map((d, i) => ({ value: i + 1, label: d }))} />
      </div>
    </Dialog>
  );
}

function TemplateEditor({
  index,
  tpl,
  doc,
  dispatch,
  issues,
  days,
  onDuplicate,
  onRemove,
}: {
  index: number;
  tpl: TemplateDocument;
  doc: ProgramDocument;
  dispatch: Dispatch<EditorAction>;
  issues: Map<string, ValidationIssue[]>;
  days: string[];
  onDuplicate: () => void;
  onRemove: () => void;
}) {
  const i18n = useI18n();
  const { t } = i18n;
  const exercises = useExercises();
  const mobility = useMobility();
  const names = useMemo(() => {
    const m = new Map<string, string>();
    for (const e of exercises.data ?? []) m.set(e.id, e.name);
    for (const e of mobility.data ?? []) m.set(e.id, e.name);
    return m;
  }, [exercises.data, mobility.data]);
  const [picking, setPicking] = useState(false);
  const base = `template.${index}`;
  const patch = (p: Partial<TemplateDocument>) => dispatch({ type: 'template', index, patch: p });
  const pickKind = tpl.sessionType === 'mobility' ? 'mobility' : 'exercise';
  return (
    <div className="stack-lg pe-template-body">
      <TextField label={t('editorTemplateName')} value={tpl.name} maxLength={80} onChange={(name) => patch({ name })} issues={issues.get(`${base}.name`)} />
      <div className="grid-2">
        <SelectField label={t('editorTemplateType')} value={tpl.sessionType} onChange={(sessionType) => patch({ sessionType })} options={SessionTypes.map((v) => ({ value: v, label: label(i18n, 'sessionType', v) }))} />
        <SelectField label={t('editorTemplateWeekday')} value={tpl.weekday} onChange={(weekday) => patch({ weekday })} options={days.map((d, i) => ({ value: i + 1, label: d }))} />
      </div>
      <TextField label={t('editorTemplateFocus')} value={tpl.focus ?? ''} maxLength={120} onChange={(v) => patch({ focus: v.trim() === '' ? null : v })} />
      <NumField label={t('editorTemplateMinutes')} value={tpl.estimatedMinutes} nullable min={5} max={300} step={5} stepper onChange={(v) => patch({ estimatedMinutes: v })} issues={issues.get(`${base}.minutes`)} />
      <CheckField label={t('editorTemplateLegs')} checked={tpl.isLegDemanding} onChange={(v) => patch({ isLegDemanding: v })} />
      <TextField label={t('editorNotes')} value={tpl.notes ?? ''} multiline onChange={(v) => patch({ notes: v.trim() === '' ? null : v })} />

      {hasExercises(tpl.sessionType) ? (
        <section className="stack" aria-label={t('editorExercises')}>
          <h4 className="overline">{t('editorExercises')}</h4>
          <Issues issues={issues.get(`${base}.exercises`)} />
          {tpl.exercises.map((ex, ei) => (
            <ExerciseCard
              key={ei}
              ex={ex}
              ei={ei}
              count={tpl.exercises.length}
              name={names.get(ex.exerciseId ?? ex.mobilityExerciseId ?? '') ?? t('editorExerciseUnknown')}
              weeks={doc.durationWeeks}
              issues={issues}
              base={`${base}.exercise.${ei}`}
              onPatch={(p) => dispatch({ type: 'exercise', template: index, index: ei, patch: p })}
              onMove={(direction) => dispatch({ type: 'moveExercise', template: index, index: ei, direction })}
              onRemove={() => dispatch({ type: 'removeExercise', template: index, index: ei })}
            />
          ))}
          <div>
            <button type="button" className="btn btn-tonal" onClick={() => setPicking(true)}>
              <Plus size={20} aria-hidden />
              {t('editorExerciseAdd')}
            </button>
          </div>
        </section>
      ) : null}

      {hasCardio(tpl.sessionType) || tpl.cardio.length > 0 ? (
        <section className="stack" aria-label={t('editorCardioBlocks')}>
          <h4 className="overline">{t('editorCardioBlocks')}</h4>
          <Issues issues={issues.get(`${base}.cardio`)} />
          {tpl.cardio.map((c, ci) => (
            <CardioCard
              key={ci}
              c={c}
              ci={ci}
              base={`${base}.cardio.${ci}`}
              issues={issues}
              onPatch={(p) => dispatch({ type: 'cardio', template: index, index: ci, patch: p })}
              onRemove={() => dispatch({ type: 'removeCardio', template: index, index: ci })}
            />
          ))}
          {hasCardio(tpl.sessionType) ? (
            <div>
              <button type="button" className="btn btn-tonal" onClick={() => dispatch({ type: 'addCardio', template: index })}>
                <Plus size={20} aria-hidden />
                {t('editorCardioAdd')}
              </button>
            </div>
          ) : null}
        </section>
      ) : null}

      <div className="row-wrap">
        <button type="button" className="btn btn-outlined" onClick={onDuplicate}>
          <Copy size={20} aria-hidden />
          {t('editorTemplateDuplicate')}
        </button>
        <button type="button" className="btn btn-outlined pe-danger" onClick={onRemove}>
          <Trash2 size={20} aria-hidden />
          {t('editorTemplateRemove')}
        </button>
      </div>
      {picking ? (
        <ExercisePicker
          kind={pickKind}
          onClose={() => setPicking(false)}
          onPick={(id) => {
            dispatch({ type: 'addExercise', template: index, exercise: newExercise(pickKind, id, tpl.exercises.length === 0 ? 'primary' : 'accessory') });
            setPicking(false);
          }}
        />
      ) : null}
    </div>
  );
}

function ExerciseCard({
  ex,
  ei,
  count,
  name,
  weeks,
  issues,
  base,
  onPatch,
  onMove,
  onRemove,
}: {
  ex: TemplateExerciseDocument;
  ei: number;
  count: number;
  name: string;
  weeks: number;
  issues: Map<string, ValidationIssue[]>;
  base: string;
  onPatch: (p: Partial<TemplateExerciseDocument>) => void;
  onMove: (d: -1 | 1) => void;
  onRemove: () => void;
}) {
  const i18n = useI18n();
  const { t } = i18n;
  const at = (k: string) => issues.get(`${base}.${k}`);
  return (
    <article className="pe-exercise">
      <div className="row">
        <span className="pe-index tabular" aria-hidden>{ei + 1}</span>
        <h5 className="title-md grow">{name}</h5>
        <button type="button" className="icon-btn" aria-label={t('editorMoveUp', { name })} disabled={ei === 0} onClick={() => onMove(-1)}>
          <ArrowUp size={20} aria-hidden />
        </button>
        <button type="button" className="icon-btn" aria-label={t('editorMoveDown', { name })} disabled={ei === count - 1} onClick={() => onMove(1)}>
          <ArrowDown size={20} aria-hidden />
        </button>
        <button type="button" className="icon-btn" aria-label={t('editorExerciseRemove', { name })} onClick={onRemove}>
          <Trash2 size={20} aria-hidden />
        </button>
      </div>
      <Issues issues={at('ref')} />
      <SelectField label={t('editorRole')} value={ex.role} onChange={(role) => onPatch({ role })} options={PrescriptionRoles.map((v) => ({ value: v, label: label(i18n, 'role', v) }))} />
      <div className="grid-2">
        <NumField label={t('editorSets')} value={ex.baseSets} min={1} max={20} stepper onChange={(v) => v != null && onPatch({ baseSets: v })} issues={at('sets')} />
        <NumField label={t('editorRestSeconds')} value={ex.restSeconds} nullable min={0} max={900} step={15} stepper onChange={(v) => onPatch({ restSeconds: v })} />
        <NumField label={t('editorRepsMin')} value={ex.baseRepsMin} nullable min={1} max={200} stepper onChange={(v) => onPatch({ baseRepsMin: v })} issues={at('reps')} />
        <NumField label={t('editorRepsMax')} value={ex.baseRepsMax} nullable min={1} max={200} stepper onChange={(v) => onPatch({ baseRepsMax: v })} />
      </div>
      <details className="pe-more">
        <summary>{t('editorMoreOptions')}</summary>
        <div className="stack-lg" style={{ paddingTop: 'var(--space-3)' }}>
          <div className="grid-2">
            <NumField label={t('editorDurationSeconds')} value={ex.durationSeconds} nullable min={0} max={3600} step={5} onChange={(v) => onPatch({ durationSeconds: v })} />
            <NumField label={t('editorDistanceMeters')} value={ex.distanceMeters} nullable min={0} max={10000} step={5} onChange={(v) => onPatch({ distanceMeters: v })} />
            <NumField label={t('editorFromWeek')} value={ex.fromWeek} nullable min={1} max={weeks} onChange={(v) => onPatch({ fromWeek: v })} issues={at('weeks')} />
            <NumField label={t('editorToWeek')} value={ex.toWeek} nullable min={1} max={weeks} onChange={(v) => onPatch({ toWeek: v })} />
          </div>
          <CheckField label={t('editorPerSide')} checked={ex.perSide} onChange={(perSide) => onPatch({ perSide })} />
          <TextField label={t('editorNotes')} value={ex.notes ?? ''} multiline onChange={(v) => onPatch({ notes: v.trim() === '' ? null : v })} />
        </div>
      </details>
    </article>
  );
}

function CardioCard({
  c,
  ci,
  base,
  issues,
  onPatch,
  onRemove,
}: {
  c: CardioBlockDocument;
  ci: number;
  base: string;
  issues: Map<string, ValidationIssue[]>;
  onPatch: (p: Partial<CardioBlockDocument>) => void;
  onRemove: () => void;
}) {
  const i18n = useI18n();
  const { t } = i18n;
  const at = (k: string) => issues.get(`${base}.${k}`);
  return (
    <article className="pe-exercise">
      <div className="row">
        <h5 className="title-md grow">{t('editorCardioBlock', { number: ci + 1 })}</h5>
        <button type="button" className="icon-btn" aria-label={t('editorCardioRemove', { number: ci + 1 })} onClick={onRemove}>
          <Trash2 size={20} aria-hidden />
        </button>
      </div>
      <SelectField label={t('editorModality')} value={c.modality} onChange={(modality) => onPatch({ modality })} options={CardioModalities.map((v) => ({ value: v, label: label(i18n, 'cardioModality', v) }))} />
      <TextField label={t('editorDescription')} value={c.description} multiline onChange={(description) => onPatch({ description })} issues={at('description')} />
      <div className="grid-2">
        <NumField label={t('editorFromWeek')} value={c.fromWeek} min={1} max={99} stepper onChange={(v) => v != null && onPatch({ fromWeek: v })} issues={at('weeks')} />
        <NumField label={t('editorToWeek')} value={c.toWeek} min={1} max={99} stepper onChange={(v) => v != null && onPatch({ toWeek: v })} />
        <NumField label={t('editorTargetMinutes')} value={c.targetMinutes} nullable min={0} max={600} step={5} stepper onChange={(v) => onPatch({ targetMinutes: v })} />
        <NumField label={t('editorRepeats')} value={c.repeats} nullable min={1} max={100} stepper onChange={(v) => onPatch({ repeats: v })} />
        <NumField label={t('editorWarmupMinutes')} value={c.warmupMinutes} nullable min={0} max={120} onChange={(v) => onPatch({ warmupMinutes: v })} />
        <NumField label={t('editorCooldownMinutes')} value={c.cooldownMinutes} nullable min={0} max={120} onChange={(v) => onPatch({ cooldownMinutes: v })} />
        <NumField label={t('editorWorkSeconds')} value={c.workSeconds} nullable min={0} max={3600} onChange={(v) => onPatch({ workSeconds: v })} />
        <NumField label={t('editorRecoverySeconds')} value={c.recoverySeconds} nullable min={0} max={3600} onChange={(v) => onPatch({ recoverySeconds: v })} />
      </div>
    </article>
  );
}
