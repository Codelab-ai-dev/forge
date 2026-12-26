import { Rationale } from "./Science.tsx";
import {
  addDays,
  formatClock,
  isLocalDate,
  SoccerSessionKinds,
  today,
  type PlannedExercise,
  type ScheduledWorkoutDto,
  type SessionPlan,
  type SoccerSessionKind,
} from '@forge/domain';
import { CalendarClock, CircleCheck, ClipboardCheck, EllipsisVertical, Link2Off, Play, RotateCcw, SkipForward, Timer } from 'lucide-react';
import { useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router';
import { useAppPath, useReadOnly } from './coach/CoachContext.tsx';
import { v7 as uuidv7 } from 'uuid';
import { useActivityLogged, useCardioLogged, useExercises, useMobility, useOpenSession, usePlan, useScheduled } from '../api/queries.ts';
import { useActiveProgramState } from '../app/programState.ts';
import { useI18n } from '../i18n/index.tsx';
import { label } from '../i18n/labels.ts';
import { strengthItems } from '../offline/liveReducer.ts';
import { useSessionActions } from '../offline/sessionActions.ts';
import { AppBar, AsyncView, ConfirmDialog, Dialog, EmptyState, SectionCard, StatusPill } from '../ui/components.tsx';
import { ScheduledPill } from '../ui/session.tsx';
import { useToast } from '../ui/toast.tsx';
import { ExerciseGuide } from './live/ExerciseGuide.tsx';
import '../styles/live.css';
import '../styles/session.css';

const range = (a: number | null, b: number | null) => {
  if (a == null && b == null) return '';
  if (a == null || b == null || a === b) return String(a ?? b);
  return `${a}–${b}`;
};

/**
 * What a scheduled session prescribes this week, with the reasons the
 * periodization engine gives for each value, and the entry point to train it.
 */
export function SessionPlanScreen() {
  const { id = '' } = useParams();
  const { t } = useI18n();
  const path = useAppPath();
  const readOnly = useReadOnly();
  const plan = usePlan(id);
  // Cache the instructions now, so "how to do it" also works offline at the gym.
  useExercises();
  useMobility();
  const scheduled = useScheduled(id).data;
  const [menu, setMenu] = useState(false);
  const type = plan.data?.type;
  const trainable = type === 'strength' && plan.data!.exercises.some((e) => !e.isMobility);
  const loggable = type === 'mobility' || type === 'soccer';
  const editable = !readOnly && (scheduled?.status === 'scheduled' || scheduled?.status === 'skipped');
  const showBar = !readOnly && scheduled?.status !== 'skipped' && ((trainable && plan.data) || loggable);
  return (
    <div className="log">
      <AppBar
        title={t('sessionPlanTitle')}
        back={path('/train')}
        actions={
          editable ? (
            <button type="button" className="icon-btn" aria-label={t('actionMore')} aria-haspopup="dialog" onClick={() => setMenu(true)}>
              <EllipsisVertical size={22} aria-hidden />
            </button>
          ) : undefined
        }
      />
      <main className={`page${showBar ? ' with-bar' : ''}`}>
        {scheduled && <Rationale session={plan.data} id={scheduled.programId}/>}<AsyncView query={plan}>
          {(p) =>
            p == null ? (
              <EmptyState icon={Link2Off} title={t('sessionPlanMissing')} body={t('sessionPlanMissingHint')} />
            ) : (
              <PlanView plan={p} scheduledId={id} scheduled={scheduled} />
            )
          }
        </AsyncView>
      </main>
      {showBar && plan.data && scheduled ? (
        trainable ? (
          <StartBar scheduled={scheduled} plan={plan.data} />
        ) : (
          <LogBar scheduled={scheduled} plan={plan.data} />
        )
      ) : null}
      {scheduled && !readOnly ? <ScheduleMenu open={menu} onClose={() => setMenu(false)} scheduled={scheduled} /> : null}
    </div>
  );
}

function PlanView({ plan, scheduledId, scheduled }: { plan: SessionPlan; scheduledId: string; scheduled?: ScheduledWorkoutDto }) {
  const readOnly = useReadOnly();
  const i18n = useI18n();
  const { t } = i18n;
  const week = plan.week;
  const subtitle = [
    t('weekNumber', { week: plan.weekNumber }),
    plan.focus,
    plan.estimatedMinutes != null ? `≈${plan.estimatedMinutes} ${t('unitMinutes')}` : null,
  ]
    .filter(Boolean)
    .join(' · ');
  return (
    <>
      <div>
        <h2 className="headline sp-name">{plan.name}</h2>
        <p className="muted sp-sub">{subtitle}</p>
        {scheduled ? (
          <div className="row-wrap" style={{ alignItems: 'center', marginTop: 'var(--space-2)' }}>
            <ScheduledPill status={scheduled.status} />
            <span className="body-sm">{i18n.shortDate(scheduled.scheduledDate)}</span>
            {scheduled.scheduledDate !== scheduled.originalDate ? (
              <span className="body-sm muted">· {t('scheduleMovedFrom', { date: i18n.shortDate(scheduled.originalDate) })}</span>
            ) : null}
          </div>
        ) : null}
        {week?.isDeload ? (
          <p style={{ marginTop: 'var(--space-3)' }}>
            <StatusPill tone="accent">{t('deloadWeek')}</StatusPill>
          </p>
        ) : null}
        {week?.notes ? <p className="body-sm" style={{ marginTop: 'var(--space-2)' }}>{week.notes}</p> : null}
        {plan.notes ? <p className="body-sm" style={{ marginTop: 'var(--space-2)' }}>{plan.notes}</p> : null}
      </div>
      <ol className="stack sp-list" style={{ listStyle: 'none', padding: 0, margin: 'var(--space-2) 0 0' }}>
        {plan.exercises.map((e) => (
          <li key={e.templateExerciseId}>
            <ExerciseTile exercise={e} />
          </li>
        ))}
      </ol>
      {plan.type === 'mobility' || plan.type === 'soccer' ? <ActivityLogged scheduledId={scheduledId} /> : null}
      {plan.cardio.length > 0 ? (
        <SectionCard title={t('cardio')}>
          <div className="stack-lg">
            {plan.cardio.map((c, i) => (
              <div key={i} className="stack">
                <p>{c.description}</p>
                {readOnly ? null : (
                  <div>
                    <CardioButton scheduledId={scheduledId} block={i} />
                  </div>
                )}
              </div>
            ))}
            <CardioLogged scheduledId={scheduledId} />
            <p className="muted body-sm">{t('cardioTolerance')}</p>
          </div>
        </SectionCard>
      ) : null}
      <p className="muted body-sm" style={{ marginTop: 'var(--space-2)' }}>
        {t('prescriptionDisclaimer')}
      </p>
    </>
  );
}

function ExerciseTile({ exercise }: { exercise: PlannedExercise }) {
  const i18n = useI18n();
  const { t } = i18n;
  const p = exercise.prescription;
  let volume = `${p.sets} × `;
  if (p.durationSeconds != null) volume += `${p.durationSeconds} s`;
  else if (p.distanceMeters != null) volume += `${p.distanceMeters} m`;
  else volume += range(p.repsMin, p.repsMax);
  if (p.perSide) volume += ` ${t('perSide')}`;
  const details = [
    p.rirMin != null ? `${t('rir')} ${range(p.rirMin, p.rirMax)}` : null,
    p.restSeconds != null ? t('restSeconds', { time: formatClock(p.restSeconds) }) : null,
  ].filter(Boolean);
  return (
    <article className="card">
      <div className="row" style={{ alignItems: 'flex-start' }}>
        <h3 className="title-md grow">{exercise.name}</h3>
        {!exercise.isMobility ? <span className="overline">{label(i18n, 'role', exercise.role)}</span> : null}
      </div>
      <p className="headline-sm accent tabular" style={{ marginTop: 'var(--space-2)' }}>
        {volume}
      </p>
      {details.length > 0 ? <p className="body-sm">{details.join(' · ')}</p> : null}
      {p.optionalExtraSets > 0 ? <p className="body-sm warning">{t('optionalExtraSets', { count: p.optionalExtraSets })}</p> : null}
      {p.notes
        .filter((n) => n !== 'extraSetsIfTolerated' && n !== 'deloadWeek')
        .map((n) => (
          <p key={n} className="body-sm muted">
            · {label(i18n, 'note', n)}
          </p>
        ))}
      {exercise.notes ? <p className="body-sm" style={{ marginTop: 'var(--space-1)' }}>{exercise.notes}</p> : null}
      <div style={{ marginTop: 'var(--space-3)' }}>
        <ExerciseGuide exerciseId={exercise.exerciseId} name={exercise.name} isMobility={exercise.isMobility} />
      </div>
    </article>
  );
}

/**
 * Starts the strength session or resumes the open one. Works offline: the
 * session and its sets get their ids here and the start is queued.
 */
function StartBar({ scheduled, plan }: { scheduled: ScheduledWorkoutDto; plan: SessionPlan }) {
  const { t } = useI18n();
  const navigate = useNavigate();
  const dispatch = useSessionActions();
  const open = useOpenSession(scheduled.id, 'strength');
  if (!open.data && (scheduled.status === 'completed' || scheduled.status === 'partial')) return null;

  const start = () => {
    if (open.data) return navigate(`/train/live/${open.data.id}`);
    const items = strengthItems(plan);
    const sessionId = uuidv7();
    dispatch({
      type: 'startStrength',
      sessionId,
      scheduledId: scheduled.id,
      performedOn: today(),
      exerciseIds: items.map(() => uuidv7()),
      setIds: items.map((e) => Array.from({ length: e.prescription.sets }, () => uuidv7())),
    });
    navigate(`/train/live/${sessionId}`);
  };

  return (
    <div className="action-bar above-nav">
      <div className="action-bar-inner">
        <button type="button" className="btn btn-filled btn-block" onClick={start} disabled={open.isPending && open.fetchStatus === 'fetching'}>
          {open.data ? <Timer size={20} aria-hidden /> : <Play size={20} aria-hidden />}
          {open.data ? t('liveResume') : t('liveStart')}
        </button>
      </div>
    </div>
  );
}

/** Logs a mobility or soccer day; works offline. */
function LogBar({ scheduled, plan }: { scheduled: ScheduledWorkoutDto; plan: SessionPlan }) {
  const { t } = useI18n();
  const [open, setOpen] = useState(false);
  if (scheduled.status === 'completed') return null;
  return (
    <>
      <div className="action-bar above-nav">
        <div className="action-bar-inner">
          <button type="button" className="btn btn-filled btn-block" onClick={() => setOpen(true)}>
            <ClipboardCheck size={20} aria-hidden />
            {plan.type === 'mobility' ? t('activityLogMobility') : t('activityLogSoccer')}
          </button>
        </div>
      </div>
      <LogActivitySheet open={open} onClose={() => setOpen(false)} scheduled={scheduled} plan={plan} />
    </>
  );
}

function LogActivitySheet({
  open,
  onClose,
  scheduled,
  plan,
}: {
  open: boolean;
  onClose: () => void;
  scheduled: ScheduledWorkoutDto;
  plan: SessionPlan;
}) {
  const i18n = useI18n();
  const { t } = i18n;
  const toast = useToast();
  const dispatch = useSessionActions();
  const mobility = plan.type === 'mobility';
  const items = plan.exercises.filter((e) => e.isMobility);
  const [done, setDone] = useState<string[]>(() => items.map((e) => e.templateExerciseId));
  const [minutes, setMinutes] = useState(String(plan.estimatedMinutes ?? (mobility ? 20 : 60)));
  const [kind, setKind] = useState<SoccerSessionKind>('teamTraining');
  const [rpe, setRpe] = useState<number | null>(null);
  const [notes, setNotes] = useState('');
  const parsed = Number(minutes.replace(',', '.'));
  const validMinutes = minutes.trim() !== '' && Number.isFinite(parsed) && parsed >= 1 && parsed <= 360;

  const save = (e: React.FormEvent) => {
    e.preventDefault();
    if (!validMinutes) return document.getElementById('activity-minutes')?.focus();
    const common = {
      sessionId: uuidv7(),
      scheduledId: scheduled.id,
      performedOn: today(),
      notes: notes.trim() === '' ? null : notes.trim(),
    };
    const seconds = Math.round(parsed * 60);
    if (mobility) dispatch({ ...common, type: 'logMobility', durationSeconds: seconds, completed: done });
    else dispatch({ ...common, type: 'logSoccer', kind, durationSeconds: seconds, rpe });
    onClose();
    toast(t('activitySaved'));
  };

  return (
    <Dialog open={open} onClose={onClose} title={mobility ? t('activityLogMobility') : t('activityLogSoccer')} sheet>
      <form className="stack-lg" onSubmit={save} noValidate>
        {mobility && items.length > 0 ? (
          <fieldset style={{ border: 0, padding: 0, margin: 0 }}>
            <legend className="label" style={{ fontSize: '0.875rem', fontWeight: 600, color: 'var(--text-2)', marginBottom: 6 }}>
              {t('activityDone')}
            </legend>
            {items.map((e) => (
              <label key={e.templateExerciseId} className="switch-row" style={{ padding: 'var(--space-2) 0' }}>
                <input
                  type="checkbox"
                  checked={done.includes(e.templateExerciseId)}
                  onChange={(ev) =>
                    setDone(ev.target.checked ? [...done, e.templateExerciseId] : done.filter((x) => x !== e.templateExerciseId))
                  }
                />
                <span>{e.name}</span>
              </label>
            ))}
          </fieldset>
        ) : null}
        {!mobility ? (
          <fieldset style={{ border: 0, padding: 0, margin: 0 }}>
            <legend className="label" style={{ fontSize: '0.875rem', fontWeight: 600, color: 'var(--text-2)', marginBottom: 6 }}>
              {t('activityKind')}
            </legend>
            <div className="row-wrap" role="radiogroup" aria-label={t('activityKind')}>
              {SoccerSessionKinds.map((k) => (
                <button key={k} type="button" role="radio" className="chip" aria-checked={k === kind} onClick={() => setKind(k)}>
                  {label(i18n, 'soccerKind', k)}
                </button>
              ))}
            </div>
          </fieldset>
        ) : null}
        <div className="field">
          <label htmlFor="activity-minutes">{t('activityDuration')}</label>
          <input
            id="activity-minutes"
            className="input"
            inputMode="numeric"
            value={minutes}
            aria-invalid={!validMinutes}
            aria-describedby={validMinutes ? undefined : 'activity-minutes-error'}
            onChange={(e) => setMinutes(e.target.value.replace(/[^0-9.,]/g, ''))}
          />
          {!validMinutes ? (
            <span className="field-error" id="activity-minutes-error">
              {t('validationRange', { min: 1, max: 360 })}
            </span>
          ) : null}
        </div>
        {!mobility ? (
          <fieldset style={{ border: 0, padding: 0, margin: 0 }}>
            <legend className="label" style={{ fontSize: '0.875rem', fontWeight: 600, color: 'var(--text-2)', marginBottom: 6 }}>
              {t('cardioRpe')}
            </legend>
            <div className="row-wrap" style={{ gap: 'var(--space-1)' }}>
              {Array.from({ length: 10 }, (_, i) => i + 1).map((r) => (
                <button
                  key={r}
                  type="button"
                  className="chip"
                  aria-pressed={rpe === r}
                  style={{ minWidth: 44, justifyContent: 'center' }}
                  onClick={() => setRpe(rpe === r ? null : r)}
                >
                  {r}
                </button>
              ))}
            </div>
          </fieldset>
        ) : null}
        <div className="field">
          <label htmlFor="activity-notes">{t('activityNotes')}</label>
          <textarea id="activity-notes" className="textarea" rows={2} value={notes} maxLength={1000} onChange={(e) => setNotes(e.target.value)} />
        </div>
        <button type="submit" className="btn btn-filled btn-block">
          {t('actionSave')}
        </button>
      </form>
    </Dialog>
  );
}

function ActivityLogged({ scheduledId }: { scheduledId: string }) {
  const i18n = useI18n();
  const logged = useActivityLogged(scheduledId).data ?? [];
  if (logged.length === 0) return null;
  return (
    <ul className="stack" style={{ listStyle: 'none', padding: 0, margin: 0 }}>
      {logged.map((a) => {
        const time = formatClock(a.durationSeconds ?? 0);
        return (
          <li key={a.id} className="row" style={{ gap: 'var(--space-2)' }}>
            <CircleCheck size={18} aria-hidden className="accent" />
            <span>
              {a.soccerKind
                ? i18n.t('activityLoggedSoccer', { time, kind: label(i18n, 'soccerKind', a.soccerKind) })
                : i18n.t('activityLogged', { time })}
            </span>
          </li>
        );
      })}
    </ul>
  );
}

/** Move, skip or restore a scheduled day. Works offline. */
function ScheduleMenu({ open, onClose, scheduled }: { open: boolean; onClose: () => void; scheduled: ScheduledWorkoutDto }) {
  const i18n = useI18n();
  const { t } = i18n;
  const toast = useToast();
  const dispatch = useSessionActions();
  const program = useActiveProgramState().data;
  const [mode, setMode] = useState<'menu' | 'move' | 'skip'>('menu');
  const [date, setDate] = useState(scheduled.scheduledDate);
  const close = () => {
    setMode('menu');
    onClose();
  };
  const base = { sessionId: scheduled.id, scheduledId: scheduled.id };
  const pending = scheduled.status === 'scheduled';

  const start = program?.program.startDate ?? null;
  const end = start ? addDays(start, program!.program.durationWeeks * 7 - 1) : null;
  const others = (program?.on(date) ?? []).filter((s) => s.id !== scheduled.id);
  const validDate = isLocalDate(date) && (!start || (date >= start && date <= end!));

  return (
    <>
      <Dialog open={open && mode === 'menu'} onClose={close} title={scheduled.nameSnapshot} sheet>
        <div className="stack">
          {pending ? (
            <>
              <button
                type="button"
                className="btn btn-outlined btn-block"
                onClick={() => {
                  setDate(scheduled.scheduledDate);
                  setMode('move');
                }}
              >
                <CalendarClock size={20} aria-hidden />
                {t('scheduleMove')}
              </button>
              <button type="button" className="btn btn-outlined btn-block" onClick={() => setMode('skip')}>
                <SkipForward size={20} aria-hidden />
                {t('scheduleSkip')}
              </button>
            </>
          ) : (
            <button
              type="button"
              className="btn btn-outlined btn-block"
              onClick={() => {
                dispatch({ ...base, type: 'restoreScheduled' });
                close();
              }}
            >
              <RotateCcw size={20} aria-hidden />
              {t('scheduleRestore')}
            </button>
          )}
        </div>
      </Dialog>

      <Dialog
        open={open && mode === 'move'}
        onClose={close}
        title={t('scheduleMove')}
        sheet
        actions={
          <>
            <button type="button" className="btn btn-text" onClick={close}>
              {t('actionCancel')}
            </button>
            <button
              type="button"
              className="btn btn-filled"
              style={{ minHeight: 'var(--touch)' }}
              disabled={!validDate || date === scheduled.scheduledDate}
              onClick={() => {
                dispatch({ ...base, type: 'moveScheduled', date });
                toast(t('scheduleMoved', { date: i18n.shortDate(date) }));
                close();
              }}
            >
              {t('actionSave')}
            </button>
          </>
        }
      >
        <div className="field">
          <label htmlFor="move-date">{t('scheduleNewDate')}</label>
          <input
            id="move-date"
            type="date"
            className="input"
            value={date}
            min={start ?? undefined}
            max={end ?? undefined}
            aria-describedby="move-date-help"
            onChange={(e) => setDate(e.target.value)}
          />
          <span className="help" id="move-date-help" aria-live="polite">
            {validDate ? i18n.longDate(date) : ''}
            {validDate && others.length > 0 ? (
              <span className="warning" style={{ display: 'block' }}>
                {t('scheduleMoveConflict', { names: others.map((o) => o.nameSnapshot).join(', ') })}
              </span>
            ) : null}
          </span>
        </div>
      </Dialog>

      <ConfirmDialog
        open={open && mode === 'skip'}
        title={t('scheduleSkip')}
        body={t('scheduleSkipBody')}
        confirmLabel={t('scheduleSkip')}
        onConfirm={() => {
          dispatch({ ...base, type: 'skipScheduled' });
          toast(t('scheduleSkipped'));
          close();
        }}
        onCancel={close}
      />
    </>
  );
}

function CardioButton({ scheduledId, block }: { scheduledId: string; block: number }) {
  const { t } = useI18n();
  const open = useOpenSession(scheduledId, 'conditioning').data;
  return (
    <Link className="btn btn-tonal" to={`/train/session/${scheduledId}/cardio/${block}`}>
      <Timer size={20} aria-hidden />
      {open ? t('cardioResume') : t('cardioStart')}
    </Link>
  );
}

function CardioLogged({ scheduledId }: { scheduledId: string }) {
  const i18n = useI18n();
  const logged = useCardioLogged(scheduledId).data ?? [];
  if (logged.length === 0) return null;
  return (
    <ul className="stack" style={{ listStyle: 'none', padding: 0, margin: 0 }}>
      {logged.map((c) => (
        <li key={c.id} className="row" style={{ gap: 'var(--space-2)' }}>
          <CircleCheck size={18} aria-hidden className="accent" />
          <span>{i18n.t('cardioLogged', { time: formatClock(c.durationSeconds), activity: label(i18n, 'cardioModality', c.modality) })}</span>
        </li>
      ))}
    </ul>
  );
}
