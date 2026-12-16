import type { ProgramDocument, WeekRule } from '@forge/domain';
import { ChevronDown, ChevronUp, CopyPlus, Plus, Trash2, TriangleAlert } from 'lucide-react';
import { useId, useState, type Dispatch } from 'react';
import { useI18n } from '../../i18n/index.tsx';
import { Dialog, StatusPill } from '../../ui/components.tsx';
import type { EditorAction, ValidationIssue, WeekPatch } from './editorLogic.ts';
import { CheckField, Issues, NumField, TextField } from './fields.tsx';

type Props = {
  doc: ProgramDocument;
  dispatch: Dispatch<EditorAction>;
  issues: Map<string, ValidationIssue[]>;
};

const r = (a: number, b: number) => (a === b ? String(a) : `${a}–${b}`);

/** The rule fields of one week, shared by the week editor and the "apply to range" sheet. */
function WeekFields({ rule: w, onChange, issues, idPrefix }: { rule: WeekRule; onChange: (p: WeekPatch) => void; issues: Map<string, ValidationIssue[]>; idPrefix: string }) {
  const { t } = useI18n();
  const at = (k: string) => issues.get(`${idPrefix}.${k}`);
  return (
    <div className="stack-lg">
      <div className="grid-2">
        <NumField label={t('editorSetsMin')} value={w.mainSetsMin} min={1} max={20} stepper onChange={(v) => v != null && onChange({ mainSetsMin: v })} issues={at('sets')} />
        <NumField label={t('editorSetsMax')} value={w.mainSetsMax} min={1} max={20} stepper onChange={(v) => v != null && onChange({ mainSetsMax: v })} />
        <NumField label={t('editorRepsMin')} value={w.mainRepsMin} min={1} max={100} stepper onChange={(v) => v != null && onChange({ mainRepsMin: v })} issues={at('reps')} />
        <NumField label={t('editorRepsMax')} value={w.mainRepsMax} min={1} max={100} stepper onChange={(v) => v != null && onChange({ mainRepsMax: v })} />
        <NumField label={t('editorRirMin')} value={w.rirMin} min={0} max={10} stepper onChange={(v) => v != null && onChange({ rirMin: v })} issues={at('rir')} />
        <NumField label={t('editorRirMax')} value={w.rirMax} min={0} max={10} stepper onChange={(v) => v != null && onChange({ rirMax: v })} />
        <NumField label={t('editorAccessoryCap')} value={w.accessorySetsCap} min={0} max={20} stepper onChange={(v) => v != null && onChange({ accessorySetsCap: v })} issues={at('cap')} />
        <NumField
          label={t('editorCardioMinutes')}
          value={w.cardioTargetMinutes ?? null}
          nullable
          min={0}
          max={600}
          step={5}
          stepper
          onChange={(v) => onChange({ cardioTargetMinutes: v })}
          issues={at('cardio')}
        />
      </div>
      <CheckField label={t('editorDeload')} checked={w.isDeload ?? false} onChange={(v) => onChange({ isDeload: v })} />
    </div>
  );
}

function RangeSheet({ doc, source, onApply, onClose }: { doc: ProgramDocument; source: WeekRule; onApply: (from: number, to: number, patch: WeekPatch) => void; onClose: () => void }) {
  const { t } = useI18n();
  const [from, setFrom] = useState(source.weekNumber);
  const [to, setTo] = useState(doc.durationWeeks);
  const [rule, setRule] = useState<WeekRule>(source);
  const n = doc.durationWeeks;
  const patch: WeekPatch = {
    mainSetsMin: rule.mainSetsMin,
    mainSetsMax: rule.mainSetsMax,
    mainRepsMin: rule.mainRepsMin,
    mainRepsMax: rule.mainRepsMax,
    rirMin: rule.rirMin,
    rirMax: rule.rirMax,
    accessorySetsCap: rule.accessorySetsCap,
    isDeload: rule.isDeload ?? false,
    cardioTargetMinutes: rule.cardioTargetMinutes ?? null,
  };
  return (
    <Dialog
      open
      sheet
      onClose={onClose}
      title={t('editorRangeTitle')}
      actions={
        <>
          <button type="button" className="btn btn-text" onClick={onClose}>
            {t('actionCancel')}
          </button>
          <button type="button" className="btn btn-filled" onClick={() => onApply(from, to, patch)}>
            {t('editorRangeApply', { from: Math.min(from, to), to: Math.max(from, to) })}
          </button>
        </>
      }
    >
      <div className="stack-lg">
        <p className="muted body-sm">{t('editorRangeBody', { week: source.weekNumber })}</p>
        <div className="grid-2">
          <NumField label={t('editorRangeFrom')} value={from} min={1} max={n} stepper onChange={(v) => v != null && setFrom(Math.min(n, Math.max(1, v)))} />
          <NumField label={t('editorRangeTo')} value={to} min={1} max={n} stepper onChange={(v) => v != null && setTo(Math.min(n, Math.max(1, v)))} />
        </div>
        <WeekFields rule={rule} onChange={(p) => setRule((x) => ({ ...x, ...p }))} issues={new Map()} idPrefix="range" />
      </div>
    </Dialog>
  );
}

function ListField({ label, value, onChange }: { label: string; value: string[]; onChange: (v: string[]) => void }) {
  const id = useId();
  const [draft, setDraft] = useState<string | null>(null);
  return (
    <div className="field">
      <label htmlFor={id}>{label}</label>
      <textarea
        id={id}
        className="textarea"
        rows={3}
        value={draft ?? value.join('\n')}
        onChange={(e) => setDraft(e.target.value)}
        // Committed on blur so Enter can add a line without the list being rebuilt under the cursor.
        onBlur={() => {
          if (draft != null) onChange(draft.split('\n').map((x) => x.trim()).filter(Boolean));
          setDraft(null);
        }}
      />
    </div>
  );
}

export function PhasesSection({ doc, dispatch, issues }: Props) {
  const { t } = useI18n();
  const [open, setOpen] = useState<number | null>(null);
  const [range, setRange] = useState<WeekRule | null>(null);
  const weekIssue = (n: number) => [...issues.entries()].some(([k]) => k === `week.${n}` || k.startsWith(`week.${n}.`));
  const last = doc.phases.length - 1;
  return (
    <div className="stack-lg">
      <Issues issues={issues.get('phases')} />
      {doc.phases.map((phase, i) => (
        <section key={phase.phaseNumber} className="card stack-lg" aria-label={t('phaseLabel', { number: phase.phaseNumber, name: phase.name })}>
          <div className="row">
            <h3 className="title-md grow">{t('editorPhaseHeading', { number: phase.phaseNumber })}</h3>
            <span className="muted body-sm">{t('weeksRange', { from: phase.startWeek, to: phase.endWeek })}</span>
            <button type="button" className="icon-btn" aria-label={t('editorPhaseRemove')} disabled={doc.phases.length <= 1} onClick={() => dispatch({ type: 'removePhase', index: i })}>
              <Trash2 size={20} aria-hidden />
            </button>
          </div>
          <TextField label={t('editorPhaseName')} value={phase.name} maxLength={80} onChange={(name) => dispatch({ type: 'phase', index: i, patch: { name } })} issues={issues.get(`phase.${i}.name`)} />
          <ListField label={t('editorPhaseGoals')} value={phase.goals} onChange={(goals) => dispatch({ type: 'phase', index: i, patch: { goals } })} />
          {i < last ? (
            <NumField
              label={t('editorPhaseEnd')}
              value={phase.endWeek}
              min={phase.startWeek}
              max={doc.durationWeeks - (last - i)}
              stepper
              deferred
              issues={issues.get(`phase.${i}.range`)}
              onChange={(v) => v != null && dispatch({ type: 'phaseEnd', index: i, endWeek: v })}
            />
          ) : null}
          <ul className="pe-weeks" style={{ listStyle: 'none', padding: 0, margin: 0 }}>
            {doc.weeks
              .filter((w) => w.weekNumber >= phase.startWeek && w.weekNumber <= phase.endWeek)
              .map((w) => {
                const expanded = open === w.weekNumber;
                const bad = weekIssue(w.weekNumber);
                return (
                  <li key={w.weekNumber} className="pe-week">
                    <button type="button" className="pe-week-head" aria-expanded={expanded} onClick={() => setOpen(expanded ? null : w.weekNumber)}>
                      <span className="wk">S{w.weekNumber}</span>
                      <span className="grow tabular body-sm">
                        {`${r(w.mainSetsMin, w.mainSetsMax)} × ${r(w.mainRepsMin, w.mainRepsMax)} · ${t('rir')} ${r(w.rirMin, w.rirMax)}`}
                        {w.cardioTargetMinutes == null ? '' : ` · ${t('cardio')} ${w.cardioTargetMinutes}′`}
                      </span>
                      {w.isDeload ? <StatusPill tone="accent">{t('editorDeloadShort')}</StatusPill> : null}
                      {bad ? <TriangleAlert size={18} aria-label={t('editorHasErrors')} className="tone-error" /> : null}
                      {expanded ? <ChevronUp size={18} aria-hidden /> : <ChevronDown size={18} aria-hidden />}
                    </button>
                    {expanded ? (
                      <div className="pe-week-body stack-lg">
                        <WeekFields rule={w} idPrefix={`week.${w.weekNumber}`} issues={issues} onChange={(patch) => dispatch({ type: 'week', weekNumber: w.weekNumber, patch })} />
                        <div>
                          <button type="button" className="btn btn-tonal" onClick={() => setRange(w)}>
                            <CopyPlus size={20} aria-hidden />
                            {t('editorRangeOpen')}
                          </button>
                        </div>
                      </div>
                    ) : null}
                  </li>
                );
              })}
          </ul>
        </section>
      ))}
      <div>
        <button type="button" className="btn btn-outlined" disabled={doc.durationWeeks <= doc.phases.length} onClick={() => dispatch({ type: 'addPhase' })}>
          <Plus size={20} aria-hidden />
          {t('editorPhaseAdd')}
        </button>
      </div>
      {range ? (
        <RangeSheet
          doc={doc}
          source={range}
          onClose={() => setRange(null)}
          onApply={(from, to, patch) => {
            dispatch({ type: 'range', from, to, patch });
            setRange(null);
          }}
        />
      ) : null}
    </div>
  );
}
