import {
  CardioModalities,
  elapsedSeconds,
  formatClock,
  IntervalPlan,
  today,
  type CardioModality,
  type PlannedCardio,
  type SessionPlan,
  type WorkoutSessionDto,
} from '@forge/domain';
import { EllipsisVertical, Flag, Link2Off, Pause, Play } from 'lucide-react';
import { useEffect, useRef, useState } from 'react';
import { useNavigate, useParams } from 'react-router';
import { v7 as uuidv7 } from 'uuid';
import { useOpenSession, usePlan } from '../api/queries.ts';
import { useI18n } from '../i18n/index.tsx';
import { label } from '../i18n/labels.ts';
import { cancelAlert, scheduleAlert, timerCue, useNow, useWakeLock } from '../lib/timers.ts';
import { useSessionActions } from '../offline/sessionActions.ts';
import { AppBar, AsyncView, ConfirmDialog, Dialog, EmptyState, ProgressBar, SectionCard } from '../ui/components.tsx';
import { useToast } from '../ui/toast.tsx';

const GOAL_PRESETS = [10, 15, 20, 30, 45, 60];

const elapsedOf = (s: WorkoutSessionDto | null | undefined, now: Date) =>
  s ? elapsedSeconds({ startedAt: s.startedAt, now, pausedAt: s.pausedAt, pausedTotalSeconds: s.pausedTotalSeconds }) : 0;

/**
 * Stopwatch for a cardio block (walk, run, bike…): counts up, optionally
 * toward a goal, or guides prescribed intervals step by step. Works offline:
 * the session id is generated here and the start is queued.
 */
export function CardioTimerScreen() {
  const { id = '', block = '0' } = useParams();
  const { t } = useI18n();
  const plan = usePlan(id);
  return (
    <AsyncView query={plan}>
      {(p) => {
        const cardio = p?.cardio[Number(block)];
        if (!p || !cardio) {
          return (
            <>
              <AppBar title={t('cardio')} back />
              <main className="page no-nav">
                <EmptyState icon={Link2Off} title={t('sessionPlanMissing')} body={t('sessionPlanMissingHint')} />
              </main>
            </>
          );
        }
        return <CardioBody scheduledId={id} plan={p} cardio={cardio} />;
      }}
    </AsyncView>
  );
}

function CardioBody({ scheduledId, plan, cardio }: { scheduledId: string; plan: SessionPlan; cardio: PlannedCardio }) {
  const i18n = useI18n();
  const { t } = i18n;
  const navigate = useNavigate();
  const toast = useToast();
  const dispatch = useSessionActions();
  const open = useOpenSession(scheduledId, 'conditioning');
  const session = open.data ?? null;
  useWakeLock(session != null);

  const [modality, setModality] = useState<CardioModality | null>(null);
  const [goalChoice, setGoalChoice] = useState<{ minutes: number | null } | null>(null);
  const [finishing, setFinishing] = useState(false);
  const [discarding, setDiscarding] = useState(false);
  const [menu, setMenu] = useState(false);

  const shownModality = modality ?? cardio.modality;
  const intervals = IntervalPlan.tryBuild(cardio);
  const goal = goalChoice ? goalChoice.minutes : (cardio.targetMinutes ?? null);
  const goals = [...new Set([...GOAL_PRESETS, ...(cardio.targetMinutes != null ? [cardio.targetMinutes] : [])])].sort((a, b) => a - b);
  const paused = session?.pausedAt != null;

  const now = useNow(250);
  const elapsed = elapsedOf(session, now);
  useCues(session, elapsed, intervals, goal);

  const start = () =>
    dispatch({
      type: 'startCardio',
      sessionId: uuidv7(),
      scheduledId,
      name: plan.type === 'conditioning' ? plan.name : `${t('cardio')} · ${plan.name}`,
      performedOn: today(),
    });

  const save = (km: number | null, rpe: number | null) => {
    setFinishing(false);
    if (!session) return;
    const seconds = elapsedOf(session, new Date());
    if (seconds < 1) return toast(t('cardioTooShort'));
    cancelAlert('cardio');
    dispatch({ type: 'finishCardio', sessionId: session.id, modality: shownModality, distanceMeters: km == null ? null : km * 1000, rpe });
    toast(t('cardioSaved', { time: formatClock(seconds) }));
    navigate(-1);
  };

  const discard = () => {
    setDiscarding(false);
    if (!session) return;
    cancelAlert('cardio');
    dispatch({ type: 'discard', sessionId: session.id });
    navigate(-1);
  };

  return (
    <>
      <AppBar
        title={t('cardio')}
        back
        actions={
          session ? (
            <button type="button" className="icon-btn" aria-label={t('actionMore')} aria-haspopup="dialog" onClick={() => setMenu(true)}>
              <EllipsisVertical size={22} aria-hidden />
            </button>
          ) : undefined
        }
      />
      <main className="page no-nav with-bar">
        <p className="title-md">{cardio.description}</p>
        <SectionCard title={t('cardioActivity')}>
          <div className="row-wrap" role="radiogroup" aria-label={t('cardioActivity')}>
            {CardioModalities.map((m) => (
              <button key={m} type="button" role="radio" className="chip" aria-checked={m === shownModality} onClick={() => setModality(m)}>
                {label(i18n, 'cardioModality', m)}
              </button>
            ))}
          </div>
        </SectionCard>
        {intervals == null ? (
          <SectionCard title={t('cardioGoal')}>
            <div className="row-wrap" role="radiogroup" aria-label={t('cardioGoal')}>
              <button type="button" role="radio" className="chip" aria-checked={goal == null} onClick={() => setGoalChoice({ minutes: null })}>
                {t('cardioGoalFree')}
              </button>
              {goals.map((g) => (
                <button key={g} type="button" role="radio" className="chip" aria-checked={goal === g} onClick={() => setGoalChoice({ minutes: g })}>
                  {g} {t('unitMinutes')}
                </button>
              ))}
            </div>
          </SectionCard>
        ) : null}
        <section className="card center" style={{ padding: 'var(--space-5)' }}>
          {intervals == null ? (
            <GoalClock elapsed={elapsed} goal={goal} paused={paused} />
          ) : (
            <IntervalClock elapsed={elapsed} plan={intervals} started={session != null} paused={paused} />
          )}
        </section>
      </main>
      <div className="action-bar">
        <div className="action-bar-inner">
          {session == null ? (
            <button type="button" className="btn btn-filled btn-block" disabled={open.isPending} onClick={start}>
              <Play size={20} aria-hidden />
              {t('cardioStart')}
            </button>
          ) : (
            <div className="grid-2">
              <button
                type="button"
                className="btn btn-outlined"
                onClick={() => dispatch({ type: paused ? 'resume' : 'pause', sessionId: session.id })}
              >
                {paused ? <Play size={20} aria-hidden /> : <Pause size={20} aria-hidden />}
                {paused ? t('actionResume') : t('actionPause')}
              </button>
              <button type="button" className="btn btn-filled" style={{ minHeight: 'var(--touch)' }} onClick={() => setFinishing(true)}>
                <Flag size={20} aria-hidden />
                {t('cardioFinish')}
              </button>
            </div>
          )}
        </div>
      </div>

      <FinishSheet open={finishing} onClose={() => setFinishing(false)} onSave={save} />
      <Dialog open={menu} onClose={() => setMenu(false)} title={t('actionMore')} sheet>
        <button
          type="button"
          className="btn btn-outlined btn-block"
          onClick={() => {
            setMenu(false);
            setDiscarding(true);
          }}
        >
          {t('liveDiscard')}
        </button>
      </Dialog>
      <ConfirmDialog
        open={discarding}
        title={t('liveDiscard')}
        body={t('liveDiscardBody')}
        confirmLabel={t('liveDiscard')}
        danger
        onConfirm={discard}
        onCancel={() => setDiscarding(false)}
      />
    </>
  );
}

/**
 * Cues the athlete in-app at interval and goal boundaries and keeps one
 * background alert scheduled for the next boundary.
 */
function useCues(session: WorkoutSessionDto | null, elapsed: number, intervals: IntervalPlan | null, goal: number | null) {
  const i18n = useI18n();
  const { t } = i18n;
  const lastStep = useRef<number | null>(null);
  const goalWasReached = useRef<boolean | null>(null);
  const alertKey = useRef<string | null>(null);
  const running = session != null && session.pausedAt == null;
  const position = intervals?.at(elapsed) ?? null;
  const step = running ? (position?.index ?? -1) : null;
  const reached = goal != null && elapsed >= goal * 60;

  useEffect(() => {
    if (step != null && lastStep.current != null && step !== lastStep.current) timerCue();
    if (step != null) lastStep.current = step;
  }, [step]);

  useEffect(() => {
    if (running && intervals == null && reached && goalWasReached.current === false) timerCue();
    goalWasReached.current = reached;
  }, [reached, running, intervals]);

  let key = 'none';
  let alert: [number, string, string] | null = null;
  if (running && intervals && position) {
    const next = intervals.steps[position.index + 1] ?? null;
    key = `step-${position.index}-${session.pausedTotalSeconds}`;
    alert = [
      position.remainingSeconds,
      next == null ? t('intervalsDone') : label(i18n, 'intervalKind', next.kind),
      next?.round == null ? t('cardio') : t('intervalRound', { n: next.round, total: intervals.rounds }),
    ];
  } else if (running && intervals == null && goal != null && !reached) {
    key = `goal-${goal}-${session.pausedTotalSeconds}`;
    alert = [goal * 60 - elapsed, t('cardioGoalReached'), t('cardioGoalAlert', { minutes: goal })];
  }

  useEffect(() => {
    if (key === alertKey.current) return;
    alertKey.current = key;
    if (!alert) cancelAlert('cardio');
    else scheduleAlert('cardio', new Date(Date.now() + alert[0] * 1000), alert[1], alert[2]);
    // `alert` is derived from `key`: re-schedule only when the boundary changes.
  }, [key]);

  useEffect(() => () => cancelAlert('cardio'), []);
}

function GoalClock({ elapsed, goal, paused }: { elapsed: number; goal: number | null; paused: boolean }) {
  const { t } = useI18n();
  const goalSeconds = goal == null ? null : goal * 60;
  const reached = goalSeconds != null && elapsed >= goalSeconds;
  return (
    <div className="stack">
      {paused ? <p className="warning title-md">{t('timerPaused')}</p> : null}
      <p className="clock" style={{ fontSize: 72 }} role="timer">
        {formatClock(elapsed)}
      </p>
      {goalSeconds != null ? (
        <>
          <ProgressBar value={elapsed / goalSeconds} />
          <p className={`title-md tabular${reached ? ' accent' : ''}`} aria-live="polite">
            {reached ? t('cardioGoalReached') : t('cardioRemaining', { time: formatClock(goalSeconds - elapsed) })}
          </p>
        </>
      ) : null}
    </div>
  );
}

function IntervalClock({ elapsed, plan, started, paused }: { elapsed: number; plan: IntervalPlan; started: boolean; paused: boolean }) {
  const i18n = useI18n();
  const { t } = i18n;
  const position = plan.at(elapsed);
  const total = plan.totalSeconds;
  if (!position) {
    return (
      <div className="stack">
        <p className="clock" style={{ fontSize: 72 }} role="timer">
          {formatClock(elapsed)}
        </p>
        <p className="title-md accent">{t('intervalsDone')}</p>
      </div>
    );
  }
  const { step } = position;
  const next = plan.steps[position.index + 1] ?? null;
  const tone = step.kind === 'work' ? 'accent' : step.kind === 'recovery' ? 'warning' : '';
  const kindLabel = label(i18n, 'intervalKind', step.kind);
  return (
    <div className="stack">
      <p className={`headline-sm ${tone}`} aria-live="polite">
        {paused ? `${kindLabel} · ${t('timerPaused')}` : kindLabel}
      </p>
      {step.round != null ? <p className="body-sm">{t('intervalRound', { n: step.round, total: plan.rounds })}</p> : null}
      <p className={`clock ${tone}`} style={{ fontSize: 72 }} role="timer">
        {formatClock(position.remainingSeconds)}
      </p>
      {next ? (
        <p className="muted body-sm">{t('intervalNext', { step: `${label(i18n, 'intervalKind', next.kind)} ${formatClock(next.seconds)}` })}</p>
      ) : null}
      <ProgressBar value={started ? elapsed / total : 0} />
      <p className="muted body-sm tabular">
        {formatClock(elapsed)} / {formatClock(total)}
      </p>
    </div>
  );
}

/** Optional distance and perceived effort before saving the block. */
function FinishSheet({ open, onClose, onSave }: { open: boolean; onClose: () => void; onSave: (km: number | null, rpe: number | null) => void }) {
  const { t } = useI18n();
  const [distance, setDistance] = useState('');
  const [rpe, setRpe] = useState<number | null>(null);
  return (
    <Dialog open={open} onClose={onClose} title={t('cardioFinish')} sheet>
      <form
        className="stack-lg"
        onSubmit={(e) => {
          e.preventDefault();
          const km = Number(distance.trim().replace(',', '.'));
          onSave(distance.trim() !== '' && Number.isFinite(km) && km > 0 ? km : null, rpe);
        }}
      >
        <div className="field">
          <label htmlFor="cardio-distance">{t('cardioDistance')}</label>
          <input id="cardio-distance" className="input" inputMode="decimal" value={distance} onChange={(e) => setDistance(e.target.value)} />
        </div>
        <fieldset style={{ border: 0, padding: 0, margin: 0 }}>
          <legend className="label" style={{ fontSize: '0.875rem', fontWeight: 600, color: 'var(--text-2)', marginBottom: 'var(--space-2)' }}>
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
        <button type="submit" className="btn btn-filled btn-block">
          {t('actionSave')}
        </button>
      </form>
    </Dialog>
  );
}
