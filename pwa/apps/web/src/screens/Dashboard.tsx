import { CalendarDays, Download, Moon, Scale, X } from 'lucide-react';
import { useEffect, useState } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router';
import { addDays, convertWeight, today, type ScheduledWorkoutDto } from '@forge/domain';
import { useMeasurements } from '../api/progressQueries.ts';
import { useLatestWeight, useMe, usePlan } from '../api/queries.ts';
import { useActiveProgramState, type ActiveProgramState } from '../app/programState.ts';
import { useI18n } from '../i18n/index.tsx';
import { dismissInstallCard, readDismissedAt, shouldShowInstallCard, useInstallState } from '../lib/install.ts';
import { label } from '../i18n/labels.ts';
import { AsyncView, MetricTile, ProgressBar, SectionCard } from '../ui/components.tsx';
import { Sparkline } from '../ui/charts.tsx';
import { ScheduledPill, SessionTypeIcon } from '../ui/session.tsx';
import { kgToUnit, weightTrend } from './progress/helpers.ts';
import { WeightDialog } from './progress/WeightDialog.tsx';
import { RecoveryTodayCard } from './Recovery.tsx';
import '../styles/install.css';
import '../styles/progress.css';
import { VerifyBanner } from './account/VerifyBanner.tsx';
import { PendingInviteCard } from './coach/PendingInvite.tsx';

export function DashboardScreen() {
  const i18n = useI18n();
  const { t } = i18n;
  const me = useMe().data;
  const program = useActiveProgramState();

  return (
    <main className="page">
      <header style={{ paddingTop: 'max(var(--space-4), env(safe-area-inset-top))' }}>
        <h1 className="headline">{t('greeting', { name: me?.athlete?.displayName ?? '' })}</h1>
        <p className="muted">{i18n.longDate(program.data?.today ?? new Date().toISOString().slice(0, 10))}</p>
      </header>
      <VerifyBanner />
      <PendingInviteCard />
      <div style={{ height: 'var(--space-2)' }} />
      <RecoveryTodayCard />
      <AsyncView query={program}>
        {(state) =>
          state == null ? (
            <SectionCard title={t('dashboardProgram')}>
              <p className="title-md">{t('dashboardNoProgram')}</p>
              <div style={{ height: 'var(--space-3)' }} />
              <Link className="btn btn-outlined" to="/profile/programs">
                {t('programsTitle')}
              </Link>
            </SectionCard>
          ) : (
            <>
              <ProgramCard state={state} />
              <TodayCards state={state} />
              <WeekCard state={state} />
            </>
          )
        }
      </AsyncView>
      <BodyWeightCard />
      <InstallCard />
    </main>
  );
}

function ProgramCard({ state }: { state: ActiveProgramState }) {
  const i18n = useI18n();
  const { t } = i18n;
  const p = state.progress;
  const headline =
    p.timeline === 'notStarted'
      ? t('dashboardStartsIn', { days: p.daysUntilStart })
      : p.timeline === 'running'
        ? t('dashboardWeekOf', { week: p.currentWeek!, total: p.durationWeeks })
        : t('dashboardProgramFinished');
  const pct = Math.round(p.elapsedFraction * 100);
  return (
    <Link className="card" to={`/profile/programs/${state.program.id}`}>
      <div className="card-head">
        <h2 className="overline">{t('dashboardProgram')}</h2>
      </div>
      <p className="title-md">{state.program.name}</p>
      <p className="display" style={{ marginTop: 'var(--space-2)' }}>
        {headline}
      </p>
      {p.phase ? <p className="accent body-sm">{t('phaseLabel', { number: p.phase.number, name: p.phase.name })}</p> : null}
      <div style={{ margin: 'var(--space-3) 0 var(--space-4)' }}>
        <ProgressBar value={p.elapsedFraction} label={t('dashboardElapsed', { percent: pct })} />
      </div>
      <div className="metrics">
        <MetricTile value={`${p.completedSessions}/${p.totalSessions}`} caption={t('dashboardSessionsDone')} />
        <MetricTile value={p.weeksRemaining} caption={t('dashboardWeeksLeft', { count: p.weeksRemaining })} />
      </div>
      {p.nextSession ? (
        <p className="body-sm" style={{ marginTop: 'var(--space-3)' }}>
          {t('dashboardNextSession', { name: p.nextSession.name, date: i18n.shortDate(p.nextSession.date) })}
        </p>
      ) : null}
    </Link>
  );
}

function TodayCards({ state }: { state: ActiveProgramState }) {
  const { t } = useI18n();
  const today = state.on(state.today);
  if (today.length === 0) {
    return (
      <SectionCard title={t('dashboardToday')}>
        <div className="row">
          <span className="muted" style={{ display: 'flex' }}>
            <Moon size={22} aria-hidden />
          </span>
          <p className="title-md">{t('dashboardRestDay')}</p>
        </div>
      </SectionCard>
    );
  }
  return (
    <>
      {today.map((s) => (
        <Link key={s.id} className="card" to={`/train/session/${s.id}`}>
          <div className="card-head">
            <h2 className="overline">{t('dashboardToday')}</h2>
            <ScheduledPill status={s.status} />
          </div>
          <TodayDetails scheduled={s} />
        </Link>
      ))}
    </>
  );
}

function TodayDetails({ scheduled }: { scheduled: ScheduledWorkoutDto }) {
  const i18n = useI18n();
  const { t } = i18n;
  const plan = usePlan(scheduled.id).data;
  const rir = plan && plan.type === 'strength' && plan.week ? [plan.week.rirMin, plan.week.rirMax] : null;
  return (
    <>
      <div className="row" style={{ gap: 'var(--space-2)' }}>
        <span className="accent" style={{ display: 'flex' }}>
          <SessionTypeIcon type={scheduled.sessionType} />
        </span>
        <span className="body-sm">{label(i18n, 'sessionType', scheduled.sessionType)}</span>
      </div>
      <p className="headline-sm" style={{ marginTop: 'var(--space-2)' }}>
        {scheduled.nameSnapshot}
      </p>
      {plan?.focus ? <p className="muted body-sm">{plan.focus}</p> : null}
      {plan ? (
        <div className="metrics" style={{ marginTop: 'var(--space-4)' }}>
          {plan.estimatedMinutes != null ? <MetricTile value={`≈${plan.estimatedMinutes}`} caption={t('unitMinutes')} /> : null}
          {plan.exercises.length > 0 ? (
            <MetricTile value={plan.exercises.length} caption={t('dashboardExercises', { count: plan.exercises.length })} />
          ) : null}
          {rir ? (
            <MetricTile
              value={<span className="accent">{rir[0] === rir[1] ? rir[0] : `${rir[0]}–${rir[1]}`}</span>}
              caption={t('targetRir')}
            />
          ) : null}
        </div>
      ) : null}
    </>
  );
}

function WeekCard({ state }: { state: ActiveProgramState }) {
  const { t } = useI18n();
  const week = state.progress.currentWeek;
  if (week == null) return null;
  const a = state.currentWeekAdherence();
  const total = state.week(week).length;
  return (
    <Link className="card" to="/train">
      <div className="card-head">
        <CalendarDays size={18} aria-hidden className="muted" />
        <h2 className="overline">{t('dashboardThisWeek')}</h2>
      </div>
      <div className="metrics">
        <MetricTile value={`${a.completed}/${total}`} caption={t('dashboardSessionsDone')} />
        <MetricTile
          value={<span className="accent">{a.percent == null ? '—' : `${Math.round(a.percent)}%`}</span>}
          caption={t('adherence')}
        />
        <MetricTile value={a.skipped} caption={t('statusSkipped')} />
      </div>
    </Link>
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

function BodyWeightCard() {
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
  return (
    <SectionCard
      title={t('bodyWeight')}
      icon={Scale}
      trailing={
        <button type="button" className="btn btn-tonal" style={{ minHeight: 'var(--touch)' }} onClick={() => setAdding(true)}>
          {t('pgWeightAdd')}
        </button>
      }
    >
      {latest.isPending && !latest.data ? (
        <p className="muted body-sm">{t('loading')}</p>
      ) : last ? (
        <Link to="/progress?tab=weight" className="row" style={{ gap: 'var(--space-4)', color: 'inherit', textDecoration: 'none', minHeight: 'var(--touch)' }}>
          <div className="grow">
            <MetricTile value={`${i18n.number(kgToUnit(last.weightKg!, unit), 1)} ${unit}`} caption={`${t('pgWeightLatest')} · ${i18n.shortDate(last.measuredOn)}`} />
            <p className="body-sm muted">
              {delta == null
                ? t('pgTrendNone')
                : delta === 0
                  ? t('pgTrendFlat')
                  : t('pgTrend30', { delta: `${delta > 0 ? '+' : '−'}${i18n.number(Math.abs(delta), 1)}`, unit })}
            </p>
          </div>
          <Sparkline values={weighed.map((m) => m.weightKg!)} label={t('pgWeightSparkLabel')} />
        </Link>
      ) : latest.isError ? (
        <p className="muted body-sm">{t('errorTitle')}</p>
      ) : (
        <p className="muted body-sm">{t('pgWeightDashEmpty')}</p>
      )}
      <WeightDialog open={adding} onClose={() => setAdding(false)} unit={unit} initialKg={last?.weightKg ?? null} />
    </SectionCard>
  );
}
