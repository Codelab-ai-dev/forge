import type { MeResponse } from "@forge/domain";
import { QueryClientProvider, useQuery } from "@tanstack/react-query";
import { CalendarDays, Eye, Send, UserMinus } from "lucide-react";
import { useEffect, useMemo, useRef, useState } from "react";
import {
  Link,
  Navigate,
  NavLink,
  Route,
  Routes,
  useNavigate,
  useParams,
} from "react-router";
import { useCoachAthletes, useRemoveAthlete } from "../../api/coachQueries.ts";
import { getAs, NetworkError, setActingAthleteId } from "../../api/http.ts";
import { createQueryClient, keys } from "../../api/queries.ts";
import {
  useActiveProgramState,
  type ActiveProgramState,
} from "../../app/programState.ts";
import { useI18n } from "../../i18n/index.tsx";
import {
  AppBar,
  AsyncView,
  ConfirmDialog,
  EmbeddedContext,
  EmptyState,
  MetricTile,
  ProgressBar,
  SectionCard,
} from "../../ui/components.tsx";
import { ScheduledPill, SessionTypeIcon } from "../../ui/session.tsx";
import { useToast } from "../../ui/toast.tsx";
import {
  ExerciseProgressScreen,
  ProgressScreen,
  SessionHistoryScreen,
} from "../Progress.tsx";
import { RecoveryScreen } from "../Recovery.tsx";
import { SessionPlanScreen } from "../SessionPlan.tsx";
import { TrainScreen } from "../Train.tsx";
import "../../styles/coach.css";
import { AssignDialog } from "./AssignDialog.tsx";
import { AthleteStatus } from "./AthleteStatus.tsx";
import { CoachViewContext, useAppPath } from "./CoachContext.tsx";

/** /coach/athletes/:athleteId/*: the coach's read-only view of one athlete. */
export function CoachAthleteScreen() {
  const { t } = useI18n();
  const { athleteId = "" } = useParams();
  const navigate = useNavigate();
  const toast = useToast();
  const athletes = useCoachAthletes();
  const remove = useRemoveAthlete();
  const [assigning, setAssigning] = useState(false);
  const [removing, setRemoving] = useState(false);
  const athlete = athletes.data?.find((a) => a.athleteId === athleteId);

  // A cache of its own per athlete: the coach's data never mixes with the
  // athlete's, and nothing here is persisted. The acting id is set while the
  // client is created so the first queries already carry the header.
  const client = useMemo(() => {
    setActingAthleteId(athleteId);
    const c = createQueryClient();
    c.setDefaultOptions({
      queries: { ...c.getDefaultOptions().queries, gcTime: 5 * 60_000 },
    });
    // `me` inside this view is the athlete's profile (units, name), loaded below with
    // an explicit header; never refetched here, since /api/auth/me is unscoped.
    c.setQueryDefaults(keys.me, {
      staleTime: Infinity,
      refetchOnMount: false,
      refetchOnWindowFocus: false,
      refetchOnReconnect: false,
    });
    return c;
  }, [athleteId]);
  const live = useRef(false);
  useEffect(() => {
    live.current = true;
    setActingAthleteId(athleteId);
    return () => {
      live.current = false;
      // Strict mode remounts right away: only clear when really left.
      setTimeout(() => {
        if (live.current) return;
        setActingAthleteId(null);
        client.clear();
      }, 0);
    };
  }, [athleteId, client]);

  const view = useMemo(
    () => ({ athleteId, basePath: `/coach/athletes/${athleteId}` }),
    [athleteId],
  );
  const athleteMe = useQuery({
    queryKey: ["coach", "athleteMe", athleteId],
    queryFn: () => getAs<MeResponse>("/api/auth/me", athleteId),
    gcTime: 0,
  });
  if (athleteMe.data && client.getQueryData(keys.me) !== athleteMe.data)
    client.setQueryData(keys.me, athleteMe.data);

  if (athletes.data === undefined || athleteMe.data === undefined) {
    return (
      <>
        <AppBar title={t("coachAthleteTitle")} back="/coach" />
        <main className="page no-nav">
          {athletes.data === undefined ? (
            <AsyncView query={athletes}>{() => null}</AsyncView>
          ) : (
            <AsyncView query={athleteMe}>{() => null}</AsyncView>
          )}
        </main>
      </>
    );
  }
  if (!athlete) {
    return (
      <>
        <AppBar title={t("coachAthleteTitle")} back="/coach" />
        <main className="page no-nav">
          <EmptyState
            icon={UserMinus}
            title={t("coachAthleteGone")}
            action={
              <Link className="btn btn-outlined" to="/coach">
                {t("coachBackToPanel")}
              </Link>
            }
          />
        </main>
      </>
    );
  }
  return (
    <div className="co-athlete-view">
      <div className="banner co-readonly" role="status">
        <Eye size={16} aria-hidden />
        <span className="grow">{t("coachReadOnlyBanner")}</span>
      </div>
      <AppBar title={athlete.displayName} back="/coach" />
      <div className="co-head page no-nav">
        <AthleteStatus athlete={athlete} />
        <div className="co-actions">
          <button
            type="button"
            className="btn btn-tonal"
            onClick={() => setAssigning(true)}
          >
            <Send size={18} aria-hidden />
            {t("coachAssignProgram")}
          </button>
          <button
            type="button"
            className="btn btn-text"
            onClick={() => setRemoving(true)}
          >
            <UserMinus size={18} aria-hidden />
            {t("coachRemoveAthlete")}
          </button>
        </div>
        <Tabs base={view.basePath} />
      </div>
      <QueryClientProvider client={client}>
        <CoachViewContext.Provider value={view}>
          <EmbeddedContext.Provider value>
            <Routes>
              <Route index element={<SummaryTab />} />
              <Route path="train" element={<TrainScreen />} />
              <Route path="train/session/:id" element={<SessionPlanScreen />} />
              <Route path="progress" element={<ProgressScreen />} />
              <Route
                path="progress/exercise/:id"
                element={<ExerciseProgressScreen />}
              />
              <Route
                path="progress/history/:sessionId"
                element={<SessionHistoryScreen />}
              />
              <Route path="recovery" element={<RecoveryScreen />} />
              <Route
                path="*"
                element={<Navigate to={view.basePath} replace />}
              />
            </Routes>
          </EmbeddedContext.Provider>
        </CoachViewContext.Provider>
      </QueryClientProvider>
      <AssignDialog
        open={assigning}
        onClose={() => setAssigning(false)}
        athleteId={athleteId}
      />
      <ConfirmDialog
        open={removing}
        title={t("coachRemoveAthlete")}
        body={t("coachRemoveAthleteBody", { name: athlete.displayName })}
        confirmLabel={t("coachRemoveAthlete")}
        danger
        onCancel={() => setRemoving(false)}
        onConfirm={() => {
          setRemoving(false);
          remove.mutate(athleteId, {
            onSuccess: () => {
              toast(t("coachAthleteRemoved"));
              navigate("/coach", { replace: true });
            },
            onError: (e) =>
              toast(
                e instanceof NetworkError
                  ? t("needsConnection")
                  : t("coachActionFailed"),
              ),
          });
        }}
      />
    </div>
  );
}

function Tabs({ base }: { base: string }) {
  const { t } = useI18n();
  const tabs = [
    { to: base, end: true, label: t("coachTabSummary") },
    { to: `${base}/train`, end: false, label: t("coachTabCalendar") },
    { to: `${base}/progress`, end: false, label: t("coachTabProgress") },
    { to: `${base}/recovery`, end: false, label: t("coachTabRecovery") },
  ];
  return (
    <nav className="co-tabs" aria-label={t("coachAthleteTitle")}>
      {tabs.map((x) => (
        <NavLink key={x.to} to={x.to} end={x.end} className="co-tab">
          {x.label}
        </NavLink>
      ))}
    </nav>
  );
}

// ── Summary ─────────────────────────────────────────────────────────────────

function SummaryTab() {
  const program = useActiveProgramState();
  return (
    <main className="page no-nav">
      <AsyncView query={program}>
        {(state) => (state ? <ProgramSummary state={state} /> : <NoProgram />)}
      </AsyncView>
    </main>
  );
}

function NoProgram() {
  const { t } = useI18n();
  return (
    <EmptyState
      icon={CalendarDays}
      title={t("coachNoProgram")}
      body={t("coachNoProgramHint")}
    />
  );
}

function ProgramSummary({ state }: { state: ActiveProgramState }) {
  const i18n = useI18n();
  const { t } = i18n;
  const path = useAppPath();
  const p = state.progress;
  const headline =
    p.timeline === "notStarted"
      ? t("dashboardStartsIn", { days: p.daysUntilStart })
      : p.timeline === "running"
        ? t("dashboardWeekOf", { week: p.currentWeek!, total: p.durationWeeks })
        : t("dashboardProgramFinished");
  const week = p.currentWeek;
  const sessions = week == null ? [] : state.week(week);
  const a = state.currentWeekAdherence();
  return (
    <>
      <SectionCard title={t("dashboardProgram")}>
        <p className="title-md">{state.program.name}</p>
        <p className="headline-sm" style={{ marginTop: "var(--space-2)" }}>
          {headline}
        </p>
        {p.phase ? (
          <p className="accent body-sm">
            {t("phaseLabel", { number: p.phase.number, name: p.phase.name })}
          </p>
        ) : null}
        <div style={{ margin: "var(--space-3) 0 var(--space-4)" }}>
          <ProgressBar
            value={p.elapsedFraction}
            label={t("dashboardElapsed", {
              percent: Math.round(p.elapsedFraction * 100),
            })}
          />
        </div>
        <div className="metrics">
          <MetricTile
            value={`${p.completedSessions}/${p.totalSessions}`}
            caption={t("dashboardSessionsDone")}
          />
          <MetricTile
            value={p.weeksRemaining}
            caption={t("dashboardWeeksLeft", { count: p.weeksRemaining })}
          />
          <MetricTile
            value={
              <span className="accent">
                {a.percent == null ? "—" : `${Math.round(a.percent)}%`}
              </span>
            }
            caption={t("adherence")}
          />
        </div>
      </SectionCard>
      {week != null ? (
        <SectionCard title={t("dashboardThisWeek")}>
          <ul className="co-list">
            {sessions.map((s) => (
              <li key={s.id}>
                <Link
                  className="co-row co-session"
                  to={path(`/train/session/${s.id}`)}
                >
                  <span
                    className={
                      s.scheduledDate === state.today ? "accent" : "muted"
                    }
                    style={{ display: "flex" }}
                  >
                    <SessionTypeIcon type={s.sessionType} />
                  </span>
                  <span className="grow">
                    <span className="title-md" style={{ display: "block" }}>
                      {s.nameSnapshot}
                    </span>
                    <span className="muted body-sm">
                      {i18n.shortDate(s.scheduledDate)}
                    </span>
                  </span>
                  <ScheduledPill status={s.status} />
                </Link>
              </li>
            ))}
          </ul>
          <div style={{ height: "var(--space-3)" }} />
          <Link className="btn btn-outlined" to={path("/train")}>
            {t("coachTabCalendar")}
          </Link>
        </SectionCard>
      ) : null}
    </>
  );
}
