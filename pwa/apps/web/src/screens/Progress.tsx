import { ScienceLink } from "./Science.tsx";
// Progress, history and body weight: only what was recorded, never invented numbers.
import { ChartLine, Dumbbell, History, Scale, Trash2 } from 'lucide-react';
import { useMemo, useState } from 'react';
import { Link, useParams, useSearchParams } from 'react-router';
import { useAppPath, useReadOnly } from './coach/CoachContext.tsx';
import type { ExerciseProgressDto, WeightUnit, HistorySessionDto, LiveExerciseDto, PersonalRecordDto, WeeklyProgressDto, WorkoutSetDto } from '@forge/domain';
import { NetworkError } from '../api/http.ts';
import { useLive, useMe } from '../api/queries.ts';
import {
  useDeleteWeight,
  useExerciseProgress,
  useExerciseSummaries,
  useHistory,
  useMeasurements,
  useWeekly,
} from '../api/progressQueries.ts';
import { useI18n, type I18n, type MessageKey } from '../i18n/index.tsx';
import { AppBar, AsyncView, ConfirmDialog, EmptyState, ErrorView, MetricTile, Segmented, SectionCard, Spinner, StatusPill, type Tone } from '../ui/components.tsx';
import { BarChart, LineChart, useSelected, type ChartPoint } from '../ui/charts.tsx';
import { useToast } from '../ui/toast.tsx';
import {
  availableMetrics,
  dayMonth,
  epochDay,
  formatDuration,
  kgToUnit,
  mergeHistory,
  metricPoints,
  sessionSeconds,
  weeklyTotals,
  weeksEmpty,
  type ExerciseMetric,
} from './progress/helpers.ts';
import { WeightDialog } from './progress/WeightDialog.tsx';
import { AiSavedReports, AiSessionPanel, AiWeekPanel } from './ai/AiPanels.tsx';
import '../styles/progress.css';

type Tab = 'overview' | 'exercises' | 'history' | 'weight';
const TABS: Tab[] = ['overview', 'exercises', 'history', 'weight'];

/** /progress: weekly overview, per-exercise progress, history list, body weight. */
export function ProgressScreen() {
  const { t } = useI18n();
  const [params, setParams] = useSearchParams();
  const raw = params.get('tab');
  const tab: Tab = TABS.find((x) => x === raw) ?? 'overview';
  const labels: Record<Tab, MessageKey> = { overview: 'pgTabOverview', exercises: 'pgTabExercises', history: 'pgTabHistory', weight: 'pgTabWeight' };
  return (
    <div className="log">
      <AppBar title={t('navProgress')} />
      <main className="page">
        <ScienceLink /><div className="pg-tabs">
          <Segmented
            label={t('pgTabsLabel')}
            value={tab}
            options={TABS.map((x) => ({ value: x, label: t(labels[x]) }))}
            onChange={(v) => setParams({ tab: v }, { replace: true })}
          />
        </div>
        {tab === 'overview' ? <OverviewTab /> : tab === 'exercises' ? <ExercisesTab /> : tab === 'history' ? <HistoryTab /> : <WeightTab />}
      </main>
    </div>
  );
}

const statusTone = (s: HistorySessionDto['status']): Tone => (s === 'completed' ? 'accent' : s === 'partial' ? 'warning' : 'muted');
const statusKey = (s: HistorySessionDto['status']): MessageKey =>
  s === 'completed' ? 'statusCompleted' : s === 'partial' ? 'statusPartial' : s === 'cancelled' ? 'pgStatusCancelled' : 'statusInProgress';

// ── Overview ────────────────────────────────────────────────────────────────

function OverviewTab() {
  const { t } = useI18n();
  const weekly = useWeekly(12);
  return (
    <AsyncView query={weekly}>
      {(weeks) => (weeks.length === 0 || weeksEmpty(weeks) ? <EmptyState icon={ChartLine} title={t('noDataYet')} body={t('pgWeeklyEmpty')} /> : <WeeklyOverview weeks={weeks} />)}
    </AsyncView>
  );
}

function WeeklyOverview({ weeks }: { weeks: WeeklyProgressDto[] }) {
  const i18n = useI18n();
  const { t, number } = i18n;
  const [sel, setSel] = useSelected(weeks.length);
  const unit = weeks[0]!.unit;
  const total = useMemo(() => weeklyTotals(weeks), [weeks]);
  const w = weeks[sel]!;
  const points: ChartPoint[] = weeks.map((x) => ({
    x: epochDay(x.weekStart),
    y: x.volume,
    xLabel: dayMonth(i18n.locale, x.weekStart),
    readout: t('pgWeekReadout', { date: dayMonth(i18n.locale, x.weekStart), value: number(x.volume), unit }),
  }));
  return (
    <div className="pg-stack">
      <SectionCard title={t('pgWeeklyVolume')}>
        <BarChart
          points={points}
          title={t('pgWeeklyVolume')}
          desc={t('pgWeeklyDesc', { count: weeks.length, unit })}
          unit={unit}
          headers={[t('pgWeekCol'), t('pgVolume')]}
          formatY={(v) => number(v)}
          selected={sel}
          onSelect={setSel}
        />
        <p className="overline" style={{ margin: 'var(--space-3) 0 var(--space-2)' }}>
          {t('pgWeekOf', { date: i18n.shortDate(w.weekStart) })}
        </p>
        <div className="metrics">
          <MetricTile value={`${number(w.volume)} ${unit}`} caption={t('pgVolume')} />
          <MetricTile value={number(w.completedSets)} caption={t('pgSets')} />
          <MetricTile value={`${number(w.cardioMinutes)} min`} caption={t('pgCardio')} />
        </div>
        <p className="body-sm muted" style={{ marginTop: 'var(--space-2)' }}>
          {w.scheduled > 0 ? t('pgSessionsOfScheduled', { done: w.done, scheduled: w.scheduled }) : t('pgNoneScheduled', { count: w.strengthSessions })}
        </p>
      </SectionCard>
      <AiWeekPanel weekStart={w.weekStart} />
      <SectionCard title={t('pgLastWeeks', { count: weeks.length })}>
        <div className="metrics">
          <MetricTile value={total.scheduled > 0 ? `${total.done}/${total.scheduled}` : '—'} caption={t('pgSessionsDone')} />
          <MetricTile value={<span className="accent">{total.adherence == null ? '—' : `${total.adherence}%`}</span>} caption={t('pgAdherence')} />
          <MetricTile value={`${number(total.cardioMinutes)} min`} caption={t('pgCardio')} />
        </div>
        {total.scheduled === 0 ? <p className="body-sm muted" style={{ marginTop: 'var(--space-2)' }}>{t('pgNoProgramHint')}</p> : null}
      </SectionCard>
      <AiSavedReports />
    </div>
  );
}

// ── Exercises ───────────────────────────────────────────────────────────────

function ExercisesTab() {
  const i18n = useI18n();
  const path = useAppPath();
  const { t, number } = i18n;
  const list = useExerciseSummaries();
  return (
    <AsyncView query={list}>
      {(items) =>
        items.length === 0 ? (
          <EmptyState icon={Dumbbell} title={t('noDataYet')} body={t('pgExercisesEmpty')} />
        ) : (
          <ul className="list-card" aria-label={t('pgTabExercises')}>
            {items.map((e) => (
              <li key={e.exerciseId}>
                <Link className="pg-link" to={path(`/progress/exercise/${e.exerciseId}`)}>
                  <div className="pg-grow">
                    <p className="title-md">{e.name}</p>
                    <p className="muted body-sm">{t('pgExerciseMeta', { sessions: e.sessions, date: i18n.shortDate(e.lastPerformedOn) })}</p>
                  </div>
                  <div className="pg-end">
                    {e.bestE1rm != null ? <p className="title-md accent">{t('pgBestE1rm', { value: number(e.bestE1rm, 1), unit: e.unit })}</p> : null}
                    {e.maxWeight != null ? <p className="muted body-sm">{t('pgMaxWeight', { value: number(e.maxWeight, 1), unit: e.unit })}</p> : null}
                  </div>
                </Link>
              </li>
            ))}
          </ul>
        )
      }
    </AsyncView>
  );
}

const metricKey: Record<ExerciseMetric, MessageKey> = { e1rm: 'pgMetricE1rm', topWeight: 'pgMetricTop', volume: 'pgMetricVolume' };

/** /progress/exercise/:id: chart and records of one exercise. */
export function ExerciseProgressScreen() {
  const { t } = useI18n();
  const path = useAppPath();
  const { id = '' } = useParams();
  const query = useExerciseProgress(id);
  return (
    <div className="log">
      <AppBar title={query.data?.summary.name ?? t('pgExercise')} back={path('/progress?tab=exercises')} />
      <main className="page">
        <AsyncView query={query}>{(data) => <ExerciseDetail data={data} />}</AsyncView>
      </main>
    </div>
  );
}

function recordLabel(i18n: I18n, r: PersonalRecordDto): string {
  const { t, number } = i18n;
  if (r.type === 'maxWeight') return t('pgRecordMaxWeight');
  if (r.type === 'estimatedOneRepMax') return t('pgRecordE1rm');
  return t('pgRecordReps', { weight: number(r.weight ?? 0, 1), unit: r.unit });
}

function ExerciseDetail({ data }: { data: ExerciseProgressDto }) {
  const i18n = useI18n();
  const path = useAppPath();
  const { t, number } = i18n;
  const { summary, points, records } = data;
  const metrics = useMemo(() => availableMetrics(points), [points]);
  const [chosen, setChosen] = useState<ExerciseMetric>('e1rm');
  const metric = metrics.includes(chosen) ? chosen : (metrics[0] ?? 'e1rm');
  const series = useMemo(() => metricPoints(points, metric), [points, metric]);
  const [sel, setSel] = useSelected(series.length);
  const unit = summary.unit;
  const chartPoints: ChartPoint[] = series.map(({ point, y }) => ({
    x: epochDay(point.performedOn),
    y,
    xLabel: dayMonth(i18n.locale, point.performedOn),
    readout: t('pgPointReadout', { date: i18n.shortDate(point.performedOn), value: number(y, 1), unit }),
  }));
  const recent = [...points].reverse().slice(0, 10);
  return (
    <div className="pg-stack">
      <div className="metrics">
        <MetricTile value={summary.sessions} caption={t('pgSessionsLabel')} />
        {summary.bestE1rm != null ? <MetricTile value={<span className="accent">{number(summary.bestE1rm, 1)}</span>} caption={`e1RM (${summary.unit})`} /> : null}
        {summary.maxWeight != null ? <MetricTile value={number(summary.maxWeight, 1)} caption={t('pgMetricTop') + ` (${summary.unit})`} /> : null}
      </div>
      <SectionCard title={t('pgEvolution')}>
        {metrics.length === 0 ? (
          <p className="muted body-sm">{t('pgChartNoData')}</p>
        ) : (
          <>
            {metrics.length > 1 ? (
              <div style={{ marginBottom: 'var(--space-3)' }}>
                <Segmented label={t('pgMetric')} value={metric} options={metrics.map((m) => ({ value: m, label: t(metricKey[m]) }))} onChange={setChosen} />
              </div>
            ) : null}
            <LineChart
              points={chartPoints}
              title={`${summary.name}: ${t(metricKey[metric])}`}
              desc={t('pgExerciseChartDesc', { metric: t(metricKey[metric]), unit, count: series.length })}
              unit={unit}
              headers={[t('pgDate'), t(metricKey[metric])]}
              formatY={(v) => number(v, 1)}
              selected={sel}
              onSelect={setSel}
            />
            {series.length === 1 ? <p className="muted body-sm">{t('pgOneSession')}</p> : null}
          </>
        )}
      </SectionCard>
      <SectionCard title={t('pgRecords')}>
        {records.length === 0 ? (
          <p className="muted body-sm">{t('pgRecordsEmpty')}</p>
        ) : (
          <ul>
            {records.map((r, i) => (
              <li key={`${r.type}-${i}`}>
                <Link className="pg-link" style={{ minHeight: 56, padding: 'var(--space-2) 0' }} to={path(`/progress/history/${r.sessionId}`)}>
                  <div className="pg-grow">
                    <p className="body-sm">{recordLabel(i18n, r)}</p>
                    <p className="muted body-sm">{i18n.shortDate(r.performedOn)}</p>
                  </div>
                  <p className="pg-end title-md accent">
                    {r.type === 'maxRepsAtWeight' ? t('pgReps', { count: r.value }) : `${number(r.value, 1)} ${r.unit}`}
                  </p>
                </Link>
              </li>
            ))}
          </ul>
        )}
      </SectionCard>
      <SectionCard title={t('pgRecentSessions')}>
        <ul>
          {recent.map((p) => (
            <li key={p.sessionId}>
              <Link className="pg-link" style={{ minHeight: 56, padding: 'var(--space-2) 0' }} to={path(`/progress/history/${p.sessionId}`)}>
                <div className="pg-grow">
                  <p className="body-sm">{i18n.shortDate(p.performedOn)}</p>
                  <p className="muted body-sm">
                    {t('pgSetsCount', { count: p.sets })} · {t('pgMetricVolume')} {number(p.volume)} {summary.unit}
                  </p>
                </div>
                <p className="pg-end title-md">
                  {p.topWeight != null ? `${number(p.topWeight, 1)} ${summary.unit}${p.topReps != null ? ` × ${p.topReps}` : ''}` : p.topReps != null ? t('pgReps', { count: p.topReps }) : '—'}
                </p>
              </Link>
            </li>
          ))}
        </ul>
      </SectionCard>
    </div>
  );
}

// ── History list ────────────────────────────────────────────────────────────

function HistoryTab() {
  const i18n = useI18n();
  const path = useAppPath();
  const { t, number } = i18n;
  const q = useHistory();
  if (q.data === undefined) return <AsyncView query={q}>{() => null}</AsyncView>;
  const sessions = mergeHistory(q.data.pages);
  if (sessions.length === 0) return <EmptyState icon={History} title={t('noDataYet')} body={t('pgHistoryEmpty')} />;
  return (
    <div className="pg-stack">
      <ul className="list-card" aria-label={t('pgTabHistory')}>
        {sessions.map((s) => {
          const dur = formatDuration(s.durationSeconds);
          return (
            <li key={s.id}>
              <Link className="pg-link" to={path(`/progress/history/${s.id}`)}>
                <div className="pg-grow">
                  <p className="title-md">{s.nameSnapshot}</p>
                  <p className="muted body-sm">
                    {i18n.shortDate(s.performedOn)}
                    {dur ? ` · ${dur}` : ''}
                  </p>
                  <p className="muted body-sm">
                    {t('pgSetsCount', { count: s.completedSets })}
                    {s.volume > 0 ? ` · ${number(s.volume)} ${s.unit}` : ''}
                  </p>
                </div>
                <StatusPill tone={statusTone(s.status)}>{t(statusKey(s.status))}</StatusPill>
              </Link>
            </li>
          );
        })}
      </ul>
      {q.isFetchNextPageError ? <ErrorView error={q.error} onRetry={() => void q.fetchNextPage()} /> : null}
      {q.hasNextPage ? (
        <button type="button" className="btn btn-outlined btn-block" style={{ minHeight: 'var(--touch)' }} disabled={q.isFetchingNextPage} onClick={() => void q.fetchNextPage()}>
          {q.isFetchingNextPage ? <Spinner small /> : null}
          {t('pgLoadMore')}
        </button>
      ) : null}
    </div>
  );
}

// ── Session detail ──────────────────────────────────────────────────────────

const setTypeKey: Partial<Record<WorkoutSetDto['setType'], MessageKey>> = {
  warmup: 'pgSetWarmup',
  approach: 'pgSetApproach',
  backoff: 'pgSetBackoff',
  failure: 'pgSetFailure',
};

function SetLine({ set }: { set: WorkoutSetDto }) {
  const { t, number } = useI18n();
  const parts: string[] = [];
  if (set.weight != null) parts.push(`${number(set.weight, 1)} ${set.unit}`);
  if (set.reps != null) parts.push(parts.length ? `× ${set.reps}` : t('pgReps', { count: set.reps }));
  if (set.durationSeconds != null) parts.push(formatDuration(set.durationSeconds) ?? '');
  const typeKey = setTypeKey[set.setType];
  return (
    <li className={`pg-set${set.status === 'skipped' ? ' skipped' : ''}`}>
      <span className="pg-set-n">{set.setNumber}</span>
      <div className="pg-grow">
        <p>
          {set.status === 'skipped' ? t('pgSetSkipped') : parts.join(' ') || '—'}
          {set.perSide && set.status !== 'skipped' ? ` ${t('pgPerSide')}` : ''}
        </p>
        {set.notes ? <p className="muted body-sm">{set.notes}</p> : null}
      </div>
      {typeKey ? <StatusPill tone="muted">{t(typeKey)}</StatusPill> : null}
      {set.rir != null && set.status === 'completed' ? <span className="muted body-sm">{t('pgRir', { rir: set.rir })}</span> : null}
    </li>
  );
}

function ExerciseBlock({ ex }: { ex: LiveExerciseDto }) {
  const { t } = useI18n();
  const sets = ex.sets.filter((s) => s.status !== 'planned');
  return (
    <SectionCard title={ex.row.nameSnapshot}>
      {ex.row.notes ? <p className="muted body-sm" style={{ marginBottom: 'var(--space-2)' }}>{ex.row.notes}</p> : null}
      {sets.length === 0 ? <p className="muted body-sm">{t('pgNoSets')}</p> : <ol>{sets.map((s) => <SetLine key={s.id} set={s} />)}</ol>}
    </SectionCard>
  );
}

/** /progress/history/:sessionId: read-only detail of a finished session. */
export function SessionHistoryScreen() {
  const i18n = useI18n();
  const path = useAppPath();
  const { t } = i18n;
  const { sessionId = '' } = useParams();
  const live = useLive(sessionId);
  const s = live.data?.session;
  return (
    <div className="log">
      <AppBar title={s?.nameSnapshot ?? t('pgSession')} back={path('/progress?tab=history')} />
      <main className="page">
        <AsyncView query={live}>
          {({ session, exercises }) => {
            const dur = formatDuration(sessionSeconds(session.startedAt, session.endedAt, session.pausedTotalSeconds));
            const done = exercises.reduce((n, e) => n + e.sets.filter((x) => x.status === 'completed').length, 0);
            const withSets = exercises.filter((e) => e.sets.some((x) => x.status !== 'planned') || e.row.notes);
            return (
              <div className="pg-stack">
                <div className="row-wrap" style={{ gap: 'var(--space-2)', alignItems: 'center' }}>
                  <StatusPill tone={statusTone(session.status)}>{t(statusKey(session.status))}</StatusPill>
                  <span className="muted body-sm">{i18n.longDate(session.performedOn)}</span>
                </div>
                <div className="metrics">
                  <MetricTile value={dur ?? '—'} caption={t('pgDuration')} />
                  <MetricTile value={done} caption={t('pgSets')} />
                </div>
                {session.notes ? (
                  <SectionCard title={t('pgSessionNote')}>
                    <p style={{ whiteSpace: 'pre-wrap' }}>{session.notes}</p>
                  </SectionCard>
                ) : null}
                {session.status === 'completed' || session.status === 'partial' ? <AiSessionPanel sessionId={session.id} /> : null}
                {withSets.length === 0 ? <EmptyState icon={Dumbbell} title={t('pgNoSets')} /> : withSets.map((e) => <ExerciseBlock key={e.row.id} ex={e} />)}
              </div>
            );
          }}
        </AsyncView>
      </main>
    </div>
  );
}

// ── Body weight ─────────────────────────────────────────────────────────────

function WeightTab() {
  const i18n = useI18n();
  const readOnly = useReadOnly();
  const { t } = i18n;
  const toast = useToast();
  const unit = useMe().data?.athlete?.preferredUnit ?? 'kg';
  const list = useMeasurements();
  const del = useDeleteWeight();
  const [adding, setAdding] = useState(false);
  const [removing, setRemoving] = useState<{ id: string; label: string } | null>(null);
  return (
    <div className="pg-stack">
      {readOnly ? null : (
        <button type="button" className="btn btn-filled btn-block" style={{ minHeight: 'var(--touch)' }} onClick={() => setAdding(true)}>
          <Scale size={20} aria-hidden />
          {t('pgWeightAdd')}
        </button>
      )}
      <AsyncView query={list}>
        {(all) => {
          const rows = all.filter((m) => m.weightKg != null);
          if (rows.length === 0) return <EmptyState icon={Scale} title={t('noDataYet')} body={t('pgWeightEmpty')} />;
          return <WeightContent rows={rows} unit={unit} onDelete={readOnly ? undefined : (id, label) => setRemoving({ id, label })} />;
        }}
      </AsyncView>
      <WeightDialog open={adding} onClose={() => setAdding(false)} unit={unit} />
      <ConfirmDialog
        open={removing != null}
        title={t('pgWeightDeleteTitle')}
        body={t('pgWeightDeleteBody', { value: removing?.label ?? '' })}
        confirmLabel={t('pgDelete')}
        danger
        onCancel={() => setRemoving(null)}
        onConfirm={() => {
          const target = removing;
          setRemoving(null);
          if (!target) return;
          del.mutate(target.id, {
            onSuccess: () => toast(t('pgWeightDeleted')),
            onError: (e) => toast(e instanceof NetworkError ? t('needsConnection') : t('saveFailed', { error: e instanceof Error ? e.message : String(e) })),
          });
        }}
      />
    </div>
  );
}

function WeightContent({ rows, unit, onDelete }: { rows: { id: string; measuredOn: string; weightKg: number | null }[]; unit: WeightUnit; onDelete?: (id: string, label: string) => void }) {
  const i18n = useI18n();
  const { t, number } = i18n;
  const [sel, setSel] = useSelected(rows.length);
  const points: ChartPoint[] = rows.map((m) => {
    const v = kgToUnit(m.weightKg!, unit);
    return {
      x: epochDay(m.measuredOn),
      y: v,
      xLabel: dayMonth(i18n.locale, m.measuredOn),
      readout: t('pgPointReadout', { date: i18n.shortDate(m.measuredOn), value: number(v, 1), unit }),
    };
  });
  const newestFirst = [...rows].reverse();
  return (
    <>
      <SectionCard title={t('bodyWeight')}>
        <LineChart
          points={points}
          title={t('bodyWeight')}
          desc={t('pgWeightChartDesc', { count: rows.length, unit })}
          unit={unit}
          headers={[t('pgDate'), t('pgWeight')]}
          formatY={(v) => number(v, 1)}
          selected={sel}
          onSelect={setSel}
        />
        {rows.length === 1 ? <p className="muted body-sm">{t('pgWeightOne')}</p> : null}
      </SectionCard>
      <ul className="list-card" aria-label={t('pgWeightList')}>
        {newestFirst.map((m) => {
          const value = `${number(kgToUnit(m.weightKg!, unit), 1)} ${unit}`;
          return (
            <li key={m.id} className="pg-row">
              <div className="pg-grow">
                <p className="title-md">{value}</p>
                <p className="muted body-sm">{i18n.shortDate(m.measuredOn)}</p>
              </div>
              {onDelete ? (
                <button
                  type="button"
                  className="icon-btn"
                  aria-label={t('pgDeleteLabel', { date: i18n.shortDate(m.measuredOn), value })}
                  onClick={() => onDelete(m.id, `${value} · ${i18n.shortDate(m.measuredOn)}`)}
                >
                  <Trash2 size={20} aria-hidden />
                </button>
              ) : null}
            </li>
          );
        })}
      </ul>
    </>
  );
}
