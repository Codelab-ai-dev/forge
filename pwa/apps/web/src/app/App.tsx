import { ScienceScreen } from "../screens/Science.tsx";
import { ApiError, NetworkError } from '../api/http.ts';
import { createSyncStoragePersister } from '@tanstack/query-sync-storage-persister';
import { PersistQueryClientProvider } from '@tanstack/react-query-persist-client';
import { useQueryClient } from '@tanstack/react-query';
import { ChartLine, CloudOff, Dumbbell, House, Microscope, Moon, RefreshCw, User } from 'lucide-react';
import { useEffect, useState, useSyncExternalStore } from 'react';
import { createBrowserRouter, Navigate, NavLink, Outlet, RouterProvider, ScrollRestoration } from 'react-router';
import { useRegisterSW } from 'virtual:pwa-register/react';
import { createQueryClient, keys, useMe } from '../api/queries.ts';
import { createI18n, detectLocale, I18nProvider, useI18n } from '../i18n/index.tsx';
import { queue } from '../offline/queue.ts';
import { refreshAfterSync } from '../offline/sessionActions.ts';
import { AppBar, EmptyState, ErrorView, Spinner } from '../ui/components.tsx';
import { ToastProvider, useToast } from '../ui/toast.tsx';
import { AuthScreen } from '../screens/Auth.tsx';
import { CardioTimerScreen } from '../screens/CardioTimer.tsx';
import { DashboardScreen } from '../screens/Dashboard.tsx';
import { ExerciseDetailScreen, LibraryScreen, MobilityDetailScreen } from '../screens/Library.tsx';
import { LiveSessionScreen } from '../screens/LiveSession.tsx';
import { OnboardingScreen } from '../screens/Onboarding.tsx';
import { EditProfileScreen, ProfileScreen } from '../screens/Profile.tsx';
import { ProgramDetailScreen, ProgramsScreen } from '../screens/Programs.tsx';
import { ExerciseProgressScreen, ProgressScreen, SessionHistoryScreen } from '../screens/Progress.tsx';
import { RecoveryScreen } from '../screens/Recovery.tsx';
import { InstallScreen } from '../screens/Install.tsx';
import { TodayRedirect } from '../screens/Today.tsx';
import { SessionPlanScreen } from '../screens/SessionPlan.tsx';
import { TrainScreen } from '../screens/Train.tsx';
import { ForgotPasswordScreen } from '../screens/account/ForgotPassword.tsx';
import { ResetPasswordScreen } from '../screens/account/ResetPassword.tsx';
import { VerifyEmailScreen } from '../screens/account/VerifyEmail.tsx';
import { CoachAthleteScreen } from '../screens/coach/CoachAthlete.tsx';
import { CoachHomeScreen } from '../screens/coach/CoachHome.tsx';
import { CoachProgramsScreen } from '../screens/coach/CoachPrograms.tsx';
import { JoinScreen } from '../screens/coach/Join.tsx';
import { AiProgramScreen } from '../screens/ai/AiProgramScreen.tsx';
import { RedoPlanScreen } from '../screens/RedoPlan.tsx';
import { ProgramEditorScreen } from '../screens/programs/ProgramEditor.tsx';
import { ProgramPreviewScreen } from '../screens/programs/ProgramPreview.tsx';
import { ConnectionsScreen, OAuthConsentScreen } from '../screens/Connections.tsx';

const queryClient = createQueryClient();
const persister = createSyncStoragePersister({ storage: window.localStorage, key: 'forge.cache.v1' });

const locale = detectLocale();

queue.configure({
  onDrained: () => refreshAfterSync(queryClient),
  onResult: (m, r) => {
    if (!r.session || r.session.id === m.sessionId) return;
    // The server kept a cardio clock already open for the day: follow it.
    if (m.type === 'startCardio') queue.remapSession(m.sessionId, r.session.id);
    // A strength session was already open: its rows have other ids, so the
    // offline changes to the new one cannot be replayed.
    if (m.type === 'startStrength') queue.dropSession(m.sessionId, createI18n(locale).t('liveAlreadyOpen'));
  },
});

// ── Guards ──────────────────────────────────────────────────────────────────

function Splash() {
  return (
    <div style={{ minHeight: '100dvh', display: 'grid', placeItems: 'center' }}>
      <Spinner />
    </div>
  );
}

/**
 * Account state decides where the user may go.
 * - guest: signed out. onboarding: signed in without an athlete profile.
 * - athlete: has an athlete profile. coach: coach area enabled (with or without a profile).
 * - user: any signed-in user.
 */
function Gate({ need }: { need: 'guest' | 'onboarding' | 'athlete' | 'coach' | 'user' }) {
  const me = useMe();
  if (me.data === undefined) {
    if (me.isError && !(me.error instanceof ApiError && me.error.status === 401)) {
      return (
        <main className="page no-nav" style={{ minHeight: '100dvh' }}>
          <ErrorView error={me.error} onRetry={() => void me.refetch()} />
        </main>
      );
    }
    if (me.fetchStatus === 'paused') return <ErrorView error={new NetworkError(null)} onRetry={() => void me.refetch()} />;
    return <Splash />;
  }
  const data = me.data;
  const allowed =
    need === 'guest'
      ? data == null
      : data == null
        ? false
        : need === 'user'
          ? true
          : need === 'coach'
            ? data.user.isCoach
            : need === 'onboarding'
              ? data.athlete == null
              : data.athlete != null;
  if (allowed) return <Outlet />;
  const home = data == null ? '/login' : data.athlete != null ? '/home' : data.user.isCoach ? '/coach' : '/onboarding';
  return <Navigate to={home} replace />;
}

// ── Shell ───────────────────────────────────────────────────────────────────

function BottomNav() {
  const { t } = useI18n();
  const tabs = [
    { to: '/home', icon: House, label: t('navHome') },
    { to: '/train', icon: Dumbbell, label: t('navTrain') },
    { to: '/progress', icon: ChartLine, label: t('navProgress') },
    { to: '/recovery', icon: Moon, label: t('navRest'), full: t('navRecovery') },
    { to: '/science', icon: Microscope, label: t('navScience'), full: t('scienceTitle') },
    { to: '/profile', icon: User, label: t('navProfile') },
  ];
  return (
    <nav className="bottom-nav" aria-label="FORGE">
      <ul>
        {tabs.map(({ to, icon: Icon, label, full }) => (
          <li key={to}>
            <NavLink to={to} aria-label={full}>
              <span className="nav-icon">
                <Icon size={22} aria-hidden />
              </span>
              {label}
            </NavLink>
          </li>
        ))}
      </ul>
    </nav>
  );
}

function Shell() {
  return (
    <>
      <Outlet />
      <BottomNav />
    </>
  );
}

// ── Status banners ──────────────────────────────────────────────────────────

const subscribeOnline = (cb: () => void) => {
  window.addEventListener('online', cb);
  window.addEventListener('offline', cb);
  return () => {
    window.removeEventListener('online', cb);
    window.removeEventListener('offline', cb);
  };
};

/** Offline and pending-sync notice, update prompt and refused-change toast. */
function StatusLayer() {
  const { t } = useI18n();
  const toast = useToast();
  const qc = useQueryClient();
  const online = useSyncExternalStore(subscribeOnline, () => navigator.onLine);
  const q = useSyncExternalStore(queue.subscribe, queue.getState);
  const {
    needRefresh: [needRefresh],
    updateServiceWorker,
  } = useRegisterSW();
  const [dismissed, setDismissed] = useState(false);

  useEffect(() => {
    if (!q.rejected) return;
    toast(q.rejected.plain ? q.rejected.message : t('syncRejected', { error: q.rejected.message }));
    queue.dismissRejected();
    refreshAfterSync(qc);
  }, [q.rejected, toast, t, qc]);

  useEffect(() => {
    // Session expired with changes waiting: ask for a new sign-in.
    if (q.needsAuth) void qc.invalidateQueries({ queryKey: keys.me });
  }, [q.needsAuth, qc]);

  const pending = q.items.length;
  return (
    <div className="status-layer">
      {!online || pending > 0 ? (
        <div className={`banner${online ? '' : ' warn'}`} role="status">
          {online ? <RefreshCw size={16} aria-hidden /> : <CloudOff size={16} aria-hidden />}
          <span className="grow">
            {!online ? t('offlineBanner') : null}
            {!online && pending > 0 ? ' ' : null}
            {pending > 0 ? t('pendingSync', { count: pending }) : null}
          </span>
        </div>
      ) : null}
      {needRefresh && !dismissed ? (
        <div className="banner" role="status">
          <span className="grow">{t('updateAvailable')}</span>
          <button type="button" className="btn btn-text" onClick={() => setDismissed(true)}>
            {t('actionClose')}
          </button>
          <button type="button" className="btn btn-tonal" onClick={() => void updateServiceWorker(true)}>
            {t('actionReload')}
          </button>
        </div>
      ) : null}
    </div>
  );
}

function Root() {
  return (
    <div className="app">
      <StatusLayer />
      <ScrollRestoration />
      <Outlet />
    </div>
  );
}

const router = createBrowserRouter([
  {
    element: <Root />,
    children: [
      {
        element: <Gate need="guest" />,
        children: [
          { path: '/login', element: <AuthScreen mode="login" /> },
          { path: '/register', element: <AuthScreen mode="register" /> },
        ],
      },
      { element: <Gate need="onboarding" />, children: [{ path: '/onboarding', element: <OnboardingScreen /> }] },
      // Email links and invites open in any account state.
      { path: '/forgot-password', element: <ForgotPasswordScreen /> },
      { path: '/reset-password', element: <ResetPasswordScreen /> },
      { path: '/verify-email', element: <VerifyEmailScreen /> },
      { path: '/join/:code', element: <JoinScreen /> },
      { path: '/oauth/authorize', element: <OAuthConsentScreen /> },
      {
        element: <Gate need="user" />,
        children: [{ path: '/programs/:id/edit', element: <ProgramEditorScreen /> }],
      },
      {
        element: <Gate need="coach" />,
        children: [
          { path: '/coach', element: <CoachHomeScreen /> },
          { path: '/coach/programs', element: <CoachProgramsScreen /> },
          { path: '/coach/athletes/:athleteId/*', element: <CoachAthleteScreen /> },
        ],
      },
      {
        element: <Gate need="athlete" />,
        children: [
          // Full-screen timers: no bottom navigation, the timer bar takes its place.
          { path: '/today', element: <TodayRedirect /> },
          { path: '/onboarding/ai', element: <AiProgramScreen /> },
          { path: '/programs/:id/preview', element: <ProgramPreviewScreen /> },
          { path: '/profile/redo', element: <RedoPlanScreen /> },
          { path: '/train/live/:sessionId', element: <LiveSessionScreen /> },
          { path: '/train/session/:id/cardio/:block', element: <CardioTimerScreen /> },
          {
            element: <Shell />,
            children: [
              { path: '/home', element: <DashboardScreen /> },
              { path: '/science', element: <ScienceScreen /> },
              { path: '/profile/install', element: <InstallScreen /> },
              { path: '/train', element: <TrainScreen /> },
              { path: '/train/session/:id', element: <SessionPlanScreen /> },
              { path: '/progress', element: <ProgressScreen /> },
              { path: '/progress/exercise/:id', element: <ExerciseProgressScreen /> },
              { path: '/progress/history/:sessionId', element: <SessionHistoryScreen /> },
              { path: '/recovery', element: <RecoveryScreen /> },
              { path: '/profile', element: <ProfileScreen /> },
              { path: '/profile/edit', element: <EditProfileScreen /> },
              { path: '/profile/programs', element: <ProgramsScreen /> },
              { path: '/profile/programs/:id', element: <ProgramDetailScreen /> },
              { path: '/profile/library', element: <LibraryScreen /> },
              { path: '/profile/connections', element: <ConnectionsScreen /> },
              { path: '/profile/library/exercise/:id', element: <ExerciseDetailScreen /> },
              { path: '/profile/library/mobility/:id', element: <MobilityDetailScreen /> },
            ],
          },
        ],
      },
      { path: '*', element: <Navigate to="/home" replace /> },
    ],
  },
]);

export function App() {
  return (
    <I18nProvider locale={locale}>
      <PersistQueryClientProvider
        client={queryClient}
        persistOptions={{ persister, maxAge: 7 * 24 * 3600_000, buster: 'v1' }}
        onSuccess={() => void queue.flush()}
      >
        <ToastProvider>
          <RouterProvider router={router} />
        </ToastProvider>
      </PersistQueryClientProvider>
    </I18nProvider>
  );
}
