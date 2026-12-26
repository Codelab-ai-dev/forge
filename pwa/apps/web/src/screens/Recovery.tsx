import type { RecoveryCheckinDto, RecoveryDecision, RecoveryStatus } from '@forge/domain';
import { RecoveryDecisions, today } from '@forge/domain';
import { CircleCheck, Moon, Pencil, ShieldAlert, TriangleAlert } from 'lucide-react';
import { useId, useState } from 'react';
import { Link } from 'react-router';
import { useReadOnly } from './coach/CoachContext.tsx';
import { useRecentCheckins, useRecoveryCheckin, useSaveCheckin, useSaveDecision } from '../api/recoveryQueries.ts';
import { useI18n, type MessageKey } from '../i18n/index.tsx';
import { AppBar, AsyncView, NumberStepper, SectionCard, StatusPill } from '../ui/components.tsx';
import { useToast } from '../ui/toast.tsx';
import {
  LOCATION_CHIPS,
  MAX_COMMENTS,
  MAX_DECISION_NOTE,
  MAX_LOCATIONS,
  MAX_LOCATION_LENGTH,
  adviceKey,
  adviceShortKey,
  buildInput,
  cleanLocations,
  decisionKey,
  emptyForm,
  formFromDto,
  hasAnyAnswer,
  knownReasons,
  reasonKey,
  statusKey,
  statusTone,
  type RecoveryForm,
} from './recovery/helpers.ts';
import '../styles/recovery.css';

const STATUS_ICON = { normal: CircleCheck, caution: TriangleAlert, priorityRecovery: ShieldAlert } as const;

/** Status pill: icon and text, never color alone. */
function StatusBadge({ status }: { status: RecoveryStatus }) {
  const { t } = useI18n();
  const IconC = STATUS_ICON[status];
  return (
    <StatusPill tone={statusTone(status)}>
      <span className="rc-pill-icon">
        <IconC size={14} aria-hidden />
      </span>
      {t(statusKey(status))}
    </StatusPill>
  );
}

/** /recovery: today's check-in, its assessment and recent check-ins. */
export function RecoveryScreen() {
  const { t } = useI18n();
  const date = today();
  const checkin = useRecoveryCheckin(date);
  const readOnly = useReadOnly();
  const [editing, setEditing] = useState(false);
  return (
    <div className="log">
      <AppBar title={t('navRecovery')} />
      <main className="page stack-lg">
        <AsyncView query={checkin}>
          {(dto) =>
            dto && (readOnly || !editing) ? (
              <TodayResult dto={dto} date={date} onEdit={readOnly ? undefined : () => setEditing(true)} />
            ) : readOnly ? (
              <SectionCard title={t('rcAssessment')} icon={Moon}>
                <p className="muted">{t('coachNoCheckinToday')}</p>
              </SectionCard>
            ) : (
              <CheckinForm date={date} initial={dto ? formFromDto(dto) : emptyForm()} onDone={() => setEditing(false)} onCancel={dto ? () => setEditing(false) : undefined} />
            )
          }
        </AsyncView>
        <Recent date={date} />
      </main>
    </div>
  );
}

// ── Form ────────────────────────────────────────────────────────────────────

function Scale({
  label,
  min,
  max,
  value,
  onChange,
  low,
  high,
  wrap,
}: {
  label: string;
  min: number;
  max: number;
  value: number | null;
  onChange: (v: number | null) => void;
  low: string;
  high: string;
  wrap?: boolean;
}) {
  const { t } = useI18n();
  const options = Array.from({ length: max - min + 1 }, (_, i) => min + i);
  return (
    <fieldset className="rc-scale">
      <legend>{label}</legend>
      <div className={`rc-scale-row${wrap ? ' wrap' : ''}`} style={{ ['--n' as string]: options.length }} role="radiogroup" aria-label={label}>
        {options.map((n) => (
          <button
            key={n}
            type="button"
            role="radio"
            className="rc-opt"
            aria-checked={value === n}
            aria-label={`${label}: ${t('rcScaleValue', { value: n, max })}`}
            onClick={() => onChange(value === n ? null : n)}
          >
            {n}
          </button>
        ))}
      </div>
      <div className="rc-ends" aria-hidden>
        <span>{low}</span>
        <span>{high}</span>
      </div>
    </fieldset>
  );
}

function CheckinForm({ date, initial, onDone, onCancel }: { date: string; initial: RecoveryForm; onDone: () => void; onCancel?: () => void }) {
  const { t } = useI18n();
  const toast = useToast();
  const save = useSaveCheckin(date);
  const [f, setF] = useState<RecoveryForm>(initial);
  const [other, setOther] = useState('');
  const commentsId = useId();
  const otherId = useId();
  const set = (patch: Partial<RecoveryForm>) => setF((s) => ({ ...s, ...patch }));
  const ready = hasAnyAnswer(f);

  const toggleLocation = (label: string) =>
    set({
      discomfortLocations: f.discomfortLocations.some((l) => l.toLocaleLowerCase() === label.toLocaleLowerCase())
        ? f.discomfortLocations.filter((l) => l.toLocaleLowerCase() !== label.toLocaleLowerCase())
        : cleanLocations([...f.discomfortLocations, label]),
    });
  const addOther = () => {
    if (other.trim()) set({ discomfortLocations: cleanLocations([...f.discomfortLocations, other]) });
    setOther('');
  };
  const chipLabels = LOCATION_CHIPS.map((c) => t(c.key));
  const customs = f.discomfortLocations.filter((l) => !chipLabels.some((c) => c.toLocaleLowerCase() === l.toLocaleLowerCase()));
  const has = (label: string) => f.discomfortLocations.some((l) => l.toLocaleLowerCase() === label.toLocaleLowerCase());

  const submit = () => {
    if (!ready || save.isPending) return;
    save.mutate(buildInput(f), {
      onSuccess: () => {
        toast(t('rcSaved'));
        onDone();
      },
    });
  };

  return (
    <form
      className="stack-lg"
      onSubmit={(e) => {
        e.preventDefault();
        submit();
      }}
    >
      <SectionCard title={t('rcTitleToday')} icon={Moon}>
        <p className="muted">{t('rcIntro')}</p>
      </SectionCard>
      <SectionCard>
        <div className="stack-lg">
          {f.sleepHours === null ? (
            <button type="button" className="btn btn-tonal btn-block" onClick={() => set({ sleepHours: 7 })}>
              {t('rcSleepHoursAdd')}
            </button>
          ) : (
            <div className="stack">
              <NumberStepper label={t('rcSleepHours')} value={f.sleepHours} step={0.5} min={0} max={24} decimals={1} onChange={(v) => set({ sleepHours: v })} />
              <button type="button" className="btn btn-text" onClick={() => set({ sleepHours: null })}>
                {t('rcClear')}
              </button>
            </div>
          )}
          <Scale label={t('rcSleepQuality')} min={1} max={5} value={f.sleepQuality} onChange={(v) => set({ sleepQuality: v })} low={t('rcSleepQualityLow')} high={t('rcSleepQualityHigh')} />
          <Scale label={t('rcEnergy')} min={1} max={5} value={f.energy} onChange={(v) => set({ energy: v })} low={t('rcEnergyLow')} high={t('rcEnergyHigh')} />
          <Scale label={t('rcFatigue')} min={1} max={5} value={f.fatigue} onChange={(v) => set({ fatigue: v })} low={t('rcFatigueLow')} high={t('rcFatigueHigh')} />
          <Scale label={t('rcSoreness')} min={0} max={10} wrap value={f.soreness} onChange={(v) => set({ soreness: v })} low={t('rcSorenessLow')} high={t('rcSorenessHigh')} />
          <Scale label={t('rcStress')} min={1} max={5} value={f.stress} onChange={(v) => set({ stress: v })} low={t('rcStressLow')} high={t('rcStressHigh')} />
        </div>
      </SectionCard>
      <SectionCard>
        <div className="stack-lg">
          <label className="rc-switch">
            <input type="checkbox" checked={f.jointDiscomfort} onChange={(e) => set({ jointDiscomfort: e.target.checked })} />
            <span>
              <span className="title-md">{t('rcJoint')}</span>
              <span className="help" style={{ display: 'block' }}>
                {t('rcJointHint')}
              </span>
            </span>
          </label>
          {f.jointDiscomfort ? (
            <>
              <fieldset className="rc-scale">
                <legend>{t('rcLocations')}</legend>
                <div className="rc-chips">
                  {LOCATION_CHIPS.map((c) => {
                    const label = t(c.key);
                    return (
                      <button key={c.value} type="button" className="chip" aria-pressed={has(label)} onClick={() => toggleLocation(label)}>
                        {label}
                      </button>
                    );
                  })}
                  {customs.map((l) => (
                    <button key={l} type="button" className="chip" aria-pressed onClick={() => toggleLocation(l)}>
                      {l}
                    </button>
                  ))}
                </div>
                {f.discomfortLocations.length < MAX_LOCATIONS ? (
                  <div className="rc-add" style={{ marginTop: 'var(--space-3)' }}>
                    <input
                      id={otherId}
                      className="input"
                      aria-label={t('rcLocationOther')}
                      placeholder={t('rcLocationOther')}
                      maxLength={MAX_LOCATION_LENGTH}
                      value={other}
                      onChange={(e) => setOther(e.target.value)}
                      onKeyDown={(e) => {
                        if (e.key === 'Enter') {
                          e.preventDefault();
                          addOther();
                        }
                      }}
                    />
                    <button type="button" className="btn btn-tonal" disabled={!other.trim()} onClick={addOther}>
                      {t('rcLocationAdd')}
                    </button>
                  </div>
                ) : null}
              </fieldset>
              <label className="rc-switch">
                <input type="checkbox" checked={f.discomfortAltersMovement} onChange={(e) => set({ discomfortAltersMovement: e.target.checked })} />
                <span>
                  <span className="title-md">{t('rcAltersMovement')}</span>
                  <span className="help" style={{ display: 'block' }}>
                    {t('rcAltersMovementHint')}
                  </span>
                </span>
              </label>
            </>
          ) : null}
          <div className="field">
            <label htmlFor={commentsId}>{t('rcComments')}</label>
            <textarea id={commentsId} className="textarea" maxLength={MAX_COMMENTS} value={f.comments} onChange={(e) => set({ comments: e.target.value })} />
          </div>
        </div>
      </SectionCard>
      {save.isError ? (
        <div className="banner warn" role="alert">
          <span className="grow">{t('rcSaveError')}</span>
        </div>
      ) : null}
      {!ready ? <p className="help">{t('rcNeedOne')}</p> : null}
      <div className="row-wrap">
        <button type="submit" className="btn btn-filled grow" disabled={!ready || save.isPending}>
          {save.isPending ? t('rcSaving') : t('rcSave')}
        </button>
        {onCancel ? (
          <button type="button" className="btn btn-outlined" onClick={onCancel}>
            {t('rcCancelEdit')}
          </button>
        ) : null}
      </div>
    </form>
  );
}

// ── Result ──────────────────────────────────────────────────────────────────

function TodayResult({ dto, date, onEdit }: { dto: RecoveryCheckinDto; date: string; onEdit?: () => void }) {
  const { t, number } = useI18n();
  const reasons = knownReasons(dto);
  const facts: string[] = [];
  if (dto.sleepHours !== null) facts.push(t('rcSleepShort', { hours: number(dto.sleepHours, 1) }));
  const scale = (key: MessageKey, v: number | null, max: number) => v !== null && facts.push(`${t(key)} ${t('rcScaleValue', { value: v, max })}`);
  scale('rcSleepQuality', dto.sleepQuality, 5);
  scale('rcEnergy', dto.energy, 5);
  scale('rcFatigue', dto.fatigue, 5);
  scale('rcSoreness', dto.soreness, 10);
  scale('rcStress', dto.stress, 5);
  if (dto.jointDiscomfort) facts.push(dto.discomfortLocations.length ? `${t('rcJoint')}: ${dto.discomfortLocations.join(', ')}` : t('rcJoint'));
  return (
    <>
      <SectionCard
        title={t('rcAssessment')}
        icon={Moon}
        highlight
        trailing={
          onEdit ? (
            <button type="button" className="btn btn-text" onClick={onEdit}>
              <Pencil size={16} aria-hidden /> {t('rcEdit')}
            </button>
          ) : undefined
        }
      >
        <div className="stack">
          <div className="rc-status">
            <StatusBadge status={dto.assessedStatus} />
          </div>
          {reasons.length > 0 ? (
            <div>
              <h3 className="overline">{t('rcReasonsTitle')}</h3>
              <ul className="rc-reasons">
                {reasons.map((r) => (
                  <li key={r}>{t(reasonKey(r))}</li>
                ))}
              </ul>
            </div>
          ) : null}
          <div>
            <h3 className="overline">{t('rcWhatToDo')}</h3>
            <p className="title-md">{t(adviceKey(dto.assessedStatus))}</p>
          </div>
          <p className="help">{t('rcGuideNote')}</p>
        </div>
      </SectionCard>
      {onEdit ? <DecisionCard dto={dto} date={date} /> : null}
      <SectionCard title={t('rcSummary')}>
        <ul className="rc-facts body-sm">
          {facts.map((f) => (
            <li key={f}>{f}</li>
          ))}
          {dto.discomfortAltersMovement ? <li>{t('rcAltersMovement')}</li> : null}
        </ul>
        {dto.comments ? <p className="muted" style={{ marginTop: 'var(--space-2)' }}>{dto.comments}</p> : null}
      </SectionCard>
    </>
  );
}

function DecisionCard({ dto, date }: { dto: RecoveryCheckinDto; date: string }) {
  const { t } = useI18n();
  const toast = useToast();
  const save = useSaveDecision(date);
  const [decision, setDecision] = useState<RecoveryDecision | null>(dto.decision);
  const [note, setNote] = useState(dto.decisionNote ?? '');
  const noteId = useId();
  const changed = decision !== null && (decision !== dto.decision || note.trim() !== (dto.decisionNote ?? ''));
  return (
    <SectionCard title={t('rcDecisionTitle')}>
      <form
        className="stack"
        onSubmit={(e) => {
          e.preventDefault();
          if (!decision) return;
          save.mutate({ decision, note: note.trim() === '' ? null : note.trim().slice(0, MAX_DECISION_NOTE) }, { onSuccess: () => toast(t('rcDecisionSaved')) });
        }}
      >
        <div className="rc-scale-row" style={{ ['--n' as string]: 3 }} role="radiogroup" aria-label={t('rcDecisionTitle')}>
          {RecoveryDecisions.map((d) => (
            <button key={d} type="button" role="radio" className="rc-opt" aria-checked={decision === d} onClick={() => setDecision(d)}>
              {t(decisionKey(d))}
            </button>
          ))}
        </div>
        <div className="field">
          <label htmlFor={noteId}>{t('rcDecisionNote')}</label>
          <textarea id={noteId} className="textarea" maxLength={MAX_DECISION_NOTE} value={note} onChange={(e) => setNote(e.target.value)} />
        </div>
        {save.isError ? (
          <p className="field-error" role="alert">
            {t('rcDecisionError')}
          </p>
        ) : null}
        <button type="submit" className="btn btn-tonal" disabled={!changed || save.isPending}>
          {t('rcDecisionSave')}
        </button>
      </form>
    </SectionCard>
  );
}

// ── Recent ──────────────────────────────────────────────────────────────────

function Recent({ date }: { date: string }) {
  const { t, shortDate } = useI18n();
  const recent = useRecentCheckins(date, 14);
  return (
    <SectionCard title={t('rcRecent')}>
      {recent.data === undefined ? (
        recent.isError ? <p className="muted">{t('rcCardRetry')}</p> : null
      ) : recent.data.length === 0 ? (
        <p className="muted">{t('rcRecentEmpty')}</p>
      ) : (
        <div>
          {recent.data.map((c) => (
            <div key={c.id} className="rc-recent">
              <span className="date body-sm tabular">{shortDate(c.date)}</span>
              <StatusBadge status={c.assessedStatus} />
            </div>
          ))}
        </div>
      )}
    </SectionCard>
  );
}

// ── Dashboard card ──────────────────────────────────────────────────────────

/**
 * Compact card for the dashboard: today's assessment, or a prompt to do the
 * check-in. Renders nothing while loading or when the request fails.
 */
export function RecoveryTodayCard() {
  const { t } = useI18n();
  const q = useRecoveryCheckin(today());
  if (q.data === undefined) return null;
  const dto = q.data;
  return (
    <SectionCard title={t('rcCardTitle')} icon={Moon}>
      {dto === null ? (
        <div className="stack">
          <p className="title-md">{t('rcCardPrompt')}</p>
          <Link className="btn btn-filled" to="/recovery">
            {t('rcCardAction')}
          </Link>
        </div>
      ) : (
        <Link to="/recovery" className="stack" style={{ color: 'inherit', textDecoration: 'none' }} aria-label={`${t(statusKey(dto.assessedStatus))}. ${t(adviceShortKey(dto.assessedStatus))} ${t('rcCardOpen')}`}>
          <div className="rc-status">
            <StatusBadge status={dto.assessedStatus} />
          </div>
          <p className="title-md">{t(adviceShortKey(dto.assessedStatus))}</p>
        </Link>
      )}
    </SectionCard>
  );
}
