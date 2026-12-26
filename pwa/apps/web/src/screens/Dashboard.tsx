import { ArrowRight, ChevronRight, Download, Plus, X } from 'lucide-react';
import { useEffect, useState } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router';
import { addDays, convertWeight, daysUntil, today, type LocalDate, type ScheduledWorkoutDto, type SessionPlan } from '@forge/domain';
import { useMeasurements } from '../api/progressQueries.ts';
import { useLatestWeight, useMe, usePlan } from '../api/queries.ts';
import { useRecoveryCheckin } from '../api/recoveryQueries.ts';
import { useActiveProgramState, type ActiveProgramState } from '../app/programState.ts';
import { useI18n } from '../i18n/index.tsx';
import { dismissInstallCard, readDismissedAt, shouldShowInstallCard, useInstallState } from '../lib/install.ts';
import { label } from '../i18n/labels.ts';
import { AsyncView } from '../ui/components.tsx';
import { Sparkline } from '../ui/charts.tsx';
import { kgToUnit, weightTrend } from './progress/helpers.ts';
import { WeightDialog } from './progress/WeightDialog.tsx';
import { statusKey, statusTone } from './recovery/helpers.ts';
import { buildWeek, todaySessions, type WeekDay } from './home/week.ts';
import '../styles/install.css';
import '../styles/progress.css';
import '../styles/home.css';
import { VerifyBanner } from './account/VerifyBanner.tsx';
import { PendingInviteCard } from './coach/PendingInvite.tsx';

/**
 * Home, laid out like a training log: the date as masthead, today's session
 * with its exercises (the one primary action), the week as a loaded barbell,
 * the program as a ruler of weeks, then check-in and body weight as log rows.
 */
export function DashboardScreen() {
  const i18n = useI18n();
  const { t } = i18n;
  const me = useMe().data;
  const program = useActiveProgramState();
  const day = program.data?.today ?? today();
  const week = program.data?.progress.timeline === 'running' ? program.data.progress : null;

  return (
    <main className="page home log">
      <header className="home-mast">
        <h1 className="home-date">
          <span className="home-date-day">{weekdayName(i18n.locale, day)}</span>
          <span className="home-date-num">{Number(day.slice(8, 10))}</span>
          <span className="home-date-month">{monthName(i18n.locale, day)}</span>
        </h1>
        <div className="home-mast-side">
          {week ? (
            <p className="home-mast-week">
              <span>{t('homeWeekShort')}</span> {week.currentWeek}
              <span className="home-mast-of">/{week.durationWeeks}</span>
            </p>
          ) : null}
          {me?.athlete ? <p className="home-mast-name">{me.athlete.displayName}</p> : null}
        </div>
      </header>
      <PendingInviteCard />
      <AsyncView query={program}>
        {(state) =>
          state == null ? (
            <NoProgram />
          ) : (
            <>
              <TodayBlock state={state} />
              <WeekBarbell state={state} />
              <ProgramRuler state={state} />
            </>
          )
        }
      </AsyncView>
      <section className="home-log" aria-label={t('homeLogTitle')}>
        <CheckinRow />
        <BodyWeightRow />
      </section>
      <VerifyBanner />
      <InstallCard />
    </main>
  );
}

const formats = new Map<string, Intl.DateTimeFormat>();
function fmt(locale: string, opts: Intl.DateTimeFormatOptions, date: LocalDate): string {
  const key = locale + JSON.stringify(opts);
  let f = formats.get(key);
  if (!f) formats.set(key, (f = new Intl.DateTimeFormat(locale, { ...opts, timeZone: 'UTC' })));
  return f.format(new Date(`${date}T00:00:00Z`));
}
const weekdayName = (l: string, d: LocalDate) => fmt(l, { weekday: 'long' }, d);
const monthName = (l: string, d: LocalDate) => fmt(l, { month: 'long' }, d);
const weekdayInitial = (l: string, d: LocalDate) => fmt(l, { weekday: 'narrow' }, d);

function NoProgram() {
  const { t } = useI18n();
  return (
    <section className="home-today" aria-labelledby="home-today-title">
      <p className="home-kicker">{t('dashboardToday')}</p>
      <h2 id="home-today-title" className="home-session-name">
        {t('homeNoProgramTitle')}
      </h2>
      <p className="home-focus">{t('homeNoProgramBody')}</p>
      <Link className="home-go" to="/profile/programs">
        {t('homeChooseProgram')}
        <ArrowRight size={22} aria-hidden />
      </Link>
    </section>
  );
}

function TodayBlock({ state }: { state: ActiveProgramState }) {
  const i18n = useI18n();
  const { t } = i18n;
  const p = state.progress;
  const sessions = todaySessions(state.on, state.today);

  if (p.timeline === 'finished') {
    return (
      <section className="home-today" aria-labelledby="home-today-title">
        <p className="home-kicker">{t('dashboardProgram')}</p>
        <h2 id="home-today-title" className="home-session-name">
          {t('dashboardProgramFinished')}
        </h2>
        <p className="home-focus">{t('homeFinishedBody', { name: state.program.name })}</p>
        <Link className="home-go" to="/profile/programs">
          {t('homeChooseProgram')}
          <ArrowRight size={22} aria-hidden />
        </Link>
      </section>
    );
  }
  if (sessions.length > 0) {
    return (
      <>
        {sessions.map((s, i) => (
          <TodaySession key={s.id} scheduled={s} primary={i === 0} />
        ))}
      </>
    );
  }
  const next = p.nextSession;
  const when = next ? (daysUntil(state.today, next.date) === 1 ? t('homeTomorrow') : i18n.shortDate(next.date)) : null;
  return (
    <section className="home-today is-rest" aria-labelledby="home-today-title">
      <p className="home-kicker">{t('dashboardToday')}</p>
      <h2 id="home-today-title" className="home-session-name">
        {p.timeline === 'notStarted' ? t('dashboardStartsIn', { days: p.daysUntilStart }) : t('homeRestTitle')}
      </h2>
      {p.timeline === 'running' ? <p className="home-focus">{t('homeRestBody')}</p> : null}
      {next ? (
        <Link className="home-next" to={`/train/session/${next.id}`}>
          <span className="home-next-when">{when}</span>
          <span className="home-next-name">{next.name}</span>
          <ChevronRight size={20} aria-hidden />
        </Link>
      ) : null}
    </section>
  );
}

function prescription(e: SessionPlan['exercises'][number], i18n: ReturnType<typeof useI18n>): string {
  const p = e.prescription;
  const reps =
    p.repsMin != null ? (p.repsMax != null && p.repsMax !== p.repsMin ? `${p.repsMin}–${p.repsMax}` : `${p.repsMin}`) : null;
  if (reps) return `${p.sets}×${reps}`;
  if (p.durationSeconds != null) return `${p.sets}×${i18n.number(p.durationSeconds)} s`;
  if (p.distanceMeters != null) return `${p.sets}×${i18n.number(p.distanceMeters)} m`;
  return `${p.sets}×`;
}

const PREVIEW = 4;

function TodaySession({ scheduled, primary }: { scheduled: ScheduledWorkoutDto; primary: boolean }) {
  const i18n = useI18n();
  const { t } = i18n;
  const plan = usePlan(scheduled.id).data;
  const open = scheduled.status === 'scheduled' || scheduled.status === 'inProgress';
  const cta = scheduled.status === 'inProgress' ? t('homeContinueSession') : open ? t('homeStartSession') : t('homeViewSession');
  const titleId = `home-today-${scheduled.id}`;
  const rir = plan && plan.type === 'strength' && plan.week ? [plan.week.rirMin, plan.week.rirMax] : null;
  const exercises = plan?.exercises ?? [];
  return (
    <section className={`home-today${primary && open ? ' is-primary' : ''}`} aria-labelledby={titleId}>
      <p className="home-kicker">
        {t('dashboardToday')} · {label(i18n, 'sessionType', scheduled.sessionType)}
        {scheduled.status !== 'scheduled' ? (
          <span className={`home-status st-${scheduled.status}`}>{label(i18n, 'scheduledStatus', scheduled.status)}</span>
        ) : null}
      </p>
      <h2 id={titleId} className="home-session-name">
        {scheduled.nameSnapshot}
      </h2>
      {plan?.focus ? <p className="home-focus">{plan.focus}</p> : null}
      {exercises.length > 0 ? (
        <ol className="home-lifts">
          {exercises.slice(0, PREVIEW).map((e, i) => (
            <li key={e.templateExerciseId}>
              <span className="home-lift-n" aria-hidden>
                {String(i + 1).padStart(2, '0')}
              </span>
              <span className="home-lift-name">{e.name}</span>
              <span className="home-lift-rx">{prescription(e, i18n)}</span>
            </li>
          ))}
          {exercises.length > PREVIEW ? (
            <li className="home-lift-more">{t('homeMoreExercises', { count: exercises.length - PREVIEW })}</li>
          ) : null}
        </ol>
      ) : null}
      {plan ? (
        <p className="home-facts">
          {plan.estimatedMinutes != null ? <span>≈{plan.estimatedMinutes} {t('unitMinutes')}</span> : null}
          {rir ? (
            <span>
              RIR {rir[0] === rir[1] ? rir[0] : `${rir[0]}–${rir[1]}`}
            </span>
          ) : null}
          {exercises.length > 0 ? <span>{exercises.length} {t('dashboardExercises', { count: exercises.length })}</span> : null}
        </p>
      ) : null}
      <Link className={`home-go${primary && open ? '' : ' is-quiet'}`} to={`/train/session/${scheduled.id}`}>
        {cta}
        <ArrowRight size={22} aria-hidden />
      </Link>
    </section>
  );
}

/** The week as a barbell: one plate per day, loaded (filled) when the session is done. */
function WeekBarbell({ state }: { state: ActiveProgramState }) {
  const { t } = useI18n();
  if (state.progress.timeline !== 'running') return null;
  const week = buildWeek(state.on, state.today);
  if (week.total === 0) return null;
  return (
    <section className="home-block" aria-labelledby="home-week-title">
      <div className="home-block-head">
        <h2 id="home-week-title" className="home-block-title">
          {t('dashboardThisWeek')}
        </h2>
        <p className="home-block-figure">
          {week.done}
          <span>/{week.total}</span>
        </p>
      </div>
      <ol className="home-bar">
        {week.days.map((d) => (
          <Plate key={d.date} day={d} />
        ))}
      </ol>
      <p className="home-legend" aria-hidden>
        <span className="lg lg-done" /> {t('statusCompleted')}
        <span className="lg lg-partial" /> {t('statusPartial')}
        <span className="lg lg-open" /> {t('statusScheduled')}
      </p>
    </section>
  );
}

function Plate({ day }: { day: WeekDay }) {
  const i18n = useI18n();
  const { t } = i18n;
  const status = (s: ScheduledWorkoutDto) => `${s.nameSnapshot}, ${label(i18n, 'scheduledStatus', s.status)}`;
  const description = `${i18n.shortDate(day.date)}${day.isToday ? ` (${t('dashboardToday')})` : ''}: ${
    day.sessions.length > 0 ? day.sessions.map(status).join('; ') : t('homeWeekRest')
  }`;
  const body = (
    <>
      <span className={`home-plate pl-${day.mark}`} aria-hidden>
        {day.mark === 'skipped' ? <X size={14} strokeWidth={3} /> : null}
      </span>
      <span className="home-plate-day" aria-hidden>
        {weekdayInitial(i18n.locale, day.date)}
      </span>
    </>
  );
  return (
    <li className={day.isToday ? 'is-today' : undefined} aria-current={day.isToday ? 'date' : undefined}>
      {day.sessions.length > 0 ? (
        <Link to={`/train/session/${day.sessions[0].id}`} aria-label={description}>
          {body}
        </Link>
      ) : (
        <span role="img" aria-label={description}>
          {body}
        </span>
      )}
    </li>
  );
}

/** The program as a ruler: one tick per week, grouped by phase, with the current week marked. */
function ProgramRuler({ state }: { state: ActiveProgramState }) {
  const { t } = useI18n();
  const p = state.progress;
  if (p.timeline === 'finished') return null;
  const weeks = p.durationWeeks;
  const current = p.currentWeek ?? 0;
  const phases = [...state.phases].sort((a, b) => a.startWeek - b.startWeek);
  return (
    <Link className="home-block home-program" to={`/profile/programs/${state.program.id}`}>
      <div className="home-block-head">
        <h2 className="home-block-title">{state.program.name}</h2>
        <ChevronRight size={20} aria-hidden className="muted" />
      </div>
      <div
        className="home-ruler"
        role="img"
        aria-label={
          p.timeline === 'running'
            ? `${t('dashboardWeekOf', { week: current, total: weeks })}${p.phase ? `, ${t('phaseLabel', { number: p.phase.number, name: p.phase.name })}` : ''}`
            : t('dashboardStartsIn', { days: p.daysUntilStart })
        }
      >
        {phases.map((ph) => (
          <div key={ph.id} className="home-ruler-phase" style={{ flexGrow: ph.endWeek - ph.startWeek + 1 }}>
            <div className="home-ruler-ticks">
              {Array.from({ length: ph.endWeek - ph.startWeek + 1 }, (_, i) => {
                const w = ph.startWeek + i;
                return <span key={w} className={w < current ? 'past' : w === current ? 'now' : undefined} />;
              })}
            </div>
            <span className={`home-ruler-name${p.phase?.number === ph.phaseNumber ? ' is-now' : ''}`}>{ph.name}</span>
          </div>
        ))}
      </div>
      <p className="home-program-stats">
        {t('homeProgramStats', { done: p.completedSessions, total: p.totalSessions, weeks: p.weeksRemaining })}
      </p>
    </Link>
  );
}

function CheckinRow() {
  const { t } = useI18n();
  const q = useRecoveryCheckin(today());
  if (q.data === undefined) return null;
  const dto = q.data;
  return (
    <Link className="home-row" to="/recovery">
      <span className="home-row-label">{t('homeCheckinLabel')}</span>
      <span className="home-row-value">
        {dto === null ? t('homeCheckinPending') : <span className={`tone-${statusTone(dto.assessedStatus)}`}>{t(statusKey(dto.assessedStatus))}</span>}
      </span>
      <span className="home-row-action">
        {dto === null ? t('homeCheckinAction') : null}
        <ChevronRight size={18} aria-hidden />
      </span>
    </Link>
  );
}

function BodyWeightRow() {
  const i18n = useI18n();
  const { t } = i18n;
  const unit = useMe().data?.athlete?.preferredUnit ?? 'kg';
  const latest = useLatestWeight();
  const day = today();
  const recent = useMeasurements(addDays(day, -90));
  const [adding, setAdding] = useState(false);
  const [params, setParams] = useSearchParams();
  const wantsWeight = params.has('weight');
  // /home?weight=1 (home-screen shortcut): open the dialog once, then drop the param.
  useEffect(() => {
    if (!wantsWeight) return;
    setAdding(true);
    setParams(
      (prev) => {
        const next = new URLSearchParams(prev);
        next.delete('weight');
        return next;
      },
      { replace: true },
    );
  }, [wantsWeight, setParams]);
  const last = latest.data?.weightKg != null ? latest.data : null;
  const weighed = (recent.data ?? []).filter((m) => m.weightKg != null && m.measuredOn >= addDays(day, -30));
  const trend = weightTrend(recent.data ?? [], day, 30);
  const delta = trend ? Math.round(convertWeight(trend.deltaKg, 'kg', unit) * 10) / 10 : null;
  const trendText =
    delta == null
      ? t('pgTrendNone')
      : delta === 0
        ? t('pgTrendFlat')
        : t('pgTrend30', { delta: `${delta > 0 ? '+' : '−'}${i18n.number(Math.abs(delta), 1)}`, unit });
  return (
    <div className="home-row home-weight">
      <Link to="/progress?tab=weight" className="home-weight-main">
        <span className="home-row-label">{t('homeWeightLabel')}</span>
        <span className="home-row-value">
          {latest.isPending && !latest.data ? (
            t('loading')
          ) : last ? (
            <>
              <strong>{i18n.number(kgToUnit(last.weightKg!, unit), 1)}</strong> {unit}
              <span className="home-row-sub">{trendText}</span>
            </>
          ) : latest.isError ? (
            t('errorTitle')
          ) : (
            t('pgWeightDashEmpty')
          )}
        </span>
        {last ? <Sparkline values={weighed.map((m) => m.weightKg!)} label={t('pgWeightSparkLabel')} /> : null}
      </Link>
      <button type="button" className="home-add" aria-label={t('pgWeightAdd')} onClick={() => setAdding(true)}>
        <Plus size={22} aria-hidden />
      </button>
      <WeightDialog open={adding} onClose={() => setAdding(false)} unit={unit} initialKg={last?.weightKg ?? null} />
    </div>
  );
}

function InstallCard() {
  const { t } = useI18n();
  const navigate = useNavigate();
  const install = useInstallState();
  const [dismissedAt, setDismissedAt] = useState(readDismissedAt);
  if (!shouldShowInstallCard({ installed: install.installed, platform: install.platform, dismissedAt, now: Date.now() })) return null;
  const open = () => {
    if (install.canPrompt) void install.prompt();
    else navigate('/profile/install');
  };
  return (
    <section className="card install-card" aria-label={t('installCardTitle')}>
      <button type="button" className="install-card-main" onClick={open}>
        <span className="accent" style={{ display: 'flex' }} aria-hidden>
          <Download size={24} />
        </span>
        <span className="grow">
          <span className="title-md" style={{ display: 'block' }}>{t('installCardTitle')}</span>
          <span className="muted body-sm" style={{ display: 'block' }}>{t('installCardBody')}</span>
        </span>
      </button>
      <button
        type="button"
        className="icon-btn"
        aria-label={t('installCardDismiss')}
        onClick={() => {
          dismissInstallCard();
          setDismissedAt(Date.now());
        }}
      >
        <X size={20} aria-hidden />
      </button>
    </section>
  );
}

