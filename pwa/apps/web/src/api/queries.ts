import type {
  ActiveProgramResponse,
  ActivityLoggedDto,
  CardioLoggedDto,
  ExerciseDto,
  LiveSessionDto,
  MeResponse,
  MeasurementDto,
  MobilityExerciseDto,
  ProgramDetailResponse,
  ProgramDto,
  ScheduledWorkoutDto,
  SessionPlan,
  SessionType,
  WorkoutSessionDto,
} from '@forge/domain';
import { QueryClient, useQuery } from '@tanstack/react-query';
import { applyLocal, cardioStartState, withEffect } from '../offline/liveReducer.ts';
import { queue } from '../offline/queue.ts';
import { ApiError, get, NetworkError } from './http.ts';

export const keys = {
  me: ['me'] as const,
  active: ['active'] as const,
  latestWeight: ['latestWeight'] as const,
  programs: ['programs'] as const,
  program: (id: string) => ['program', id] as const,
  scheduled: (id: string) => ['scheduled', id] as const,
  plan: (scheduledId: string) => ['plan', scheduledId] as const,
  open: (scheduledId: string, type: SessionType) => ['open', scheduledId, type] as const,
  cardioLogged: (scheduledId: string) => ['cardioLogged', scheduledId] as const,
  activity: (scheduledId: string) => ['activity', scheduledId] as const,
  live: (sessionId: string) => ['live', sessionId] as const,
  exercises: ['exercises'] as const,
  alternatives: (exerciseId: string) => ['alternatives', exerciseId] as const,
  mobility: ['mobility'] as const,
};

export function createQueryClient() {
  return new QueryClient({
    defaultOptions: {
      queries: {
        // Cached data is shown immediately and kept for a week, so the app
        // opens at the gym without a connection.
        staleTime: 30_000,
        gcTime: 7 * 24 * 3600_000,
        networkMode: 'offlineFirst',
        retry: (count, error) => !(error instanceof NetworkError) && !(error instanceof ApiError && error.permanent) && count < 2,
        refetchOnWindowFocus: true,
      },
    },
  });
}

const OPEN_STATUSES = ['inProgress', 'paused'];

// ── Session and account ─────────────────────────────────────────────────────

/** Signed-in user and athlete; null when signed out. */
export const useMe = () =>
  useQuery({
    queryKey: keys.me,
    queryFn: async () => {
      try {
        return await get<MeResponse>('/api/auth/me');
      } catch (e) {
        if (e instanceof ApiError && e.status === 401) return null;
        throw e;
      }
    },
  });

export const useLatestWeight = () =>
  useQuery({ queryKey: keys.latestWeight, queryFn: () => get<MeasurementDto | null>('/api/athlete/latest-weight') });

// ── Programs ────────────────────────────────────────────────────────────────

/** Active program; scheduled statuses include changes still waiting to be sent. */
export const useActiveProgram = () =>
  useQuery({
    queryKey: keys.active,
    queryFn: async () => withPendingEffects(await get<ActiveProgramResponse | null>('/api/programs/active')),
  });

export function withPendingEffects(data: ActiveProgramResponse | null): ActiveProgramResponse | null {
  const effects = queue.effects();
  if (!data || effects.length === 0) return data;
  return { ...data, schedule: data.schedule.map((s) => effects.filter((e) => e.scheduledId === s.id).reduce(withEffect, s)) };
}

export const usePrograms = () => useQuery({ queryKey: keys.programs, queryFn: () => get<ProgramDto[]>('/api/programs') });

export const useProgram = (id: string) =>
  useQuery({ queryKey: keys.program(id), queryFn: () => get<ProgramDetailResponse>(`/api/programs/${id}`) });

export const useScheduled = (id: string) =>
  useQuery({
    queryKey: keys.scheduled(id),
    queryFn: async () => {
      const s = await get<ScheduledWorkoutDto>(`/api/scheduled/${id}`);
      return queue
        .effects()
        .filter((e) => e.scheduledId === id)
        .reduce(withEffect, s);
    },
  });

export const usePlan = (scheduledId: string) =>
  useQuery({ queryKey: keys.plan(scheduledId), queryFn: () => get<SessionPlan | null>(`/api/scheduled/${scheduledId}/plan`) });

export const useActivityLogged = (scheduledId: string) =>
  useQuery({
    queryKey: keys.activity(scheduledId),
    queryFn: () => get<ActivityLoggedDto[]>(`/api/scheduled/${scheduledId}/activity`),
  });

export const useCardioLogged = (scheduledId: string) =>
  useQuery({
    queryKey: keys.cardioLogged(scheduledId),
    queryFn: () => get<CardioLoggedDto[]>(`/api/scheduled/${scheduledId}/cardio`),
  });

// ── Live sessions ───────────────────────────────────────────────────────────

/** Rebases changes still in the queue on top of server state. */
function rebase(state: LiveSessionDto): LiveSessionDto {
  return queue.pendingItemsFor(state.session.id).reduce((acc, item) => applyLocal(acc, item.mutation, item.resolved), state);
}

/** Unfinished session of a type for a scheduled workout, including one opened offline. */
export const useOpenSession = (scheduledId: string, type: SessionType) =>
  useQuery({
    queryKey: keys.open(scheduledId, type),
    queryFn: async (): Promise<WorkoutSessionDto | null> => {
      const server = await get<WorkoutSessionDto | null>(`/api/scheduled/${scheduledId}/open/${type}`);
      let state: LiveSessionDto | null = server && { session: server, exercises: [] };
      if (!state) {
        // A session opened offline and not sent yet.
        const started = queue.pending().find((m) => (m.type === 'startCardio' || m.type === 'startStrength') && m.scheduledId === scheduledId);
        if (started?.type === 'startCardio' && type === 'conditioning') state = cardioStartState(started, null);
        if (started?.type === 'startStrength' && type === 'strength') {
          // Only the id and status matter here; the live view has the full state.
          const base = cardioStartState({ ...started, type: 'startCardio', name: '' }, null);
          state = { ...base, session: { ...base.session, sessionType: 'strength' } };
        }
      }
      if (!state) return null;
      const s = rebase(state).session;
      return OPEN_STATUSES.includes(s.status) ? s : null;
    },
  });

export const useLive = (sessionId: string) =>
  useQuery({
    queryKey: keys.live(sessionId),
    queryFn: async () => rebase(await get<LiveSessionDto>(`/api/sessions/${sessionId}/live`)),
  });

// ── Library ─────────────────────────────────────────────────────────────────

export const useExercises = () =>
  useQuery({ queryKey: keys.exercises, queryFn: () => get<ExerciseDto[]>('/api/library/exercises'), staleTime: 3600_000 });

/** Seeded alternatives of an exercise (for substituting it when the machine is busy). */
export const useAlternatives = (exerciseId: string | null) =>
  useQuery({
    queryKey: keys.alternatives(exerciseId ?? ''),
    queryFn: () => get<ExerciseDto[]>(`/api/library/exercises/${exerciseId}/alternatives`),
    enabled: exerciseId != null,
    staleTime: 3600_000,
  });

export const useMobility = () =>
  useQuery({ queryKey: keys.mobility, queryFn: () => get<MobilityExerciseDto[]>('/api/library/mobility'), staleTime: 3600_000 });
