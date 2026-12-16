import type {
  ActiveProgramResponse,
  LiveSessionDto,
  MeResponse,
  SessionPlan,
  ScheduledWorkoutDto,
  SessionMutation,
  WorkoutSessionDto,
} from '@forge/domain';
import { useQueryClient, type QueryClient } from '@tanstack/react-query';
import { useCallback } from 'react';
import { v7 as uuidv7 } from 'uuid';
import type { ExerciseDto } from '@forge/domain';
import { keys } from '../api/queries.ts';
import { applyLocal, cardioStartState, scheduledEffect, strengthStartState, withEffect, type ScheduledEffect } from './liveReducer.ts';
import { queue } from './queue.ts';

export type DistributiveOmit<T, K extends PropertyKey> = T extends unknown ? Omit<T, K> : never;
export type SessionAction = DistributiveOmit<SessionMutation, 'id' | 'at'>;
/** A session action without its session id, for screens bound to one session. */
export type BoundAction = DistributiveOmit<SessionAction, 'sessionId'>;

const OPEN = ['inProgress', 'paused'];

/** Cached state of a session, from its live view or from an "open session" query. */
function cachedSession(qc: QueryClient, sessionId: string): LiveSessionDto | null {
  const live = qc.getQueryData<LiveSessionDto>(keys.live(sessionId));
  if (live) return live;
  for (const [, data] of qc.getQueriesData<WorkoutSessionDto | null>({ queryKey: ['open'] })) {
    if (data?.id === sessionId) return { session: data, exercises: [] };
  }
  return null;
}

function cachedScheduled(qc: QueryClient, scheduledId: string | null | undefined): ScheduledWorkoutDto | null {
  if (!scheduledId) return null;
  return (
    qc.getQueryData<ScheduledWorkoutDto>(keys.scheduled(scheduledId)) ??
    qc.getQueryData<ActiveProgramResponse | null>(keys.active)?.schedule.find((s) => s.id === scheduledId) ??
    null
  );
}

/** Writes [after] to every cached view of the session. */
function writeSession(qc: QueryClient, after: LiveSessionDto, created: boolean) {
  const id = after.session.id;
  if (created || qc.getQueryData(keys.live(id))) qc.setQueryData(keys.live(id), after);
  const scheduledId = after.session.scheduledWorkoutId;
  if (scheduledId) {
    const key = keys.open(scheduledId, after.session.sessionType);
    const current = qc.getQueryData<WorkoutSessionDto | null>(key);
    if (current === undefined || current === null || current.id === id) {
      qc.setQueryData(key, OPEN.includes(after.session.status) ? after.session : null);
    }
  }
}

function writeScheduled(qc: QueryClient, effect: ScheduledEffect) {
  qc.setQueryData<ActiveProgramResponse | null>(keys.active, (data) =>
    data ? { ...data, schedule: data.schedule.map((s) => (s.id === effect.scheduledId ? withEffect(s, effect) : s)) } : data,
  );
  qc.setQueryData<ScheduledWorkoutDto>(keys.scheduled(effect.scheduledId), (s) => (s ? withEffect(s, effect) : s));
}

/**
 * Applies a live-session change locally and queues it for the server. Works
 * the same online and offline. Returns the state after the change.
 */
export function dispatchSessionAction(
  qc: QueryClient,
  action: SessionAction,
  /** Library data for a substitution when it is not in the cached library yet. */
  hint?: ExerciseDto | null,
): LiveSessionDto | null {
  const m = { ...action, id: uuidv7(), at: new Date().toISOString() } as SessionMutation;
  const before = cachedSession(qc, m.sessionId);
  const scheduledId = 'scheduledId' in m ? m.scheduledId : before?.session.scheduledWorkoutId;
  const scheduled = cachedScheduled(qc, scheduledId);

  const resolved =
    m.type === 'substituteExercise'
      ? (qc.getQueryData<ExerciseDto[]>(keys.exercises)?.find((x) => x.id === m.exerciseId) ?? (hint?.id === m.exerciseId ? hint : null))
      : null;
  const resolvedExercise = resolved && {
    id: resolved.id,
    name: resolved.name,
    loadType: resolved.loadType,
    isUnilateral: resolved.isUnilateral,
  };

  let after: LiveSessionDto | null = null;
  if (m.type === 'startCardio') after = cardioStartState(m, scheduled?.weekNumber ?? null);
  else if (m.type === 'startStrength') {
    const plan = qc.getQueryData<SessionPlan | null>(keys.plan(m.scheduledId));
    const unit = qc.getQueryData<MeResponse | null>(keys.me)?.athlete?.preferredUnit ?? 'kg';
    if (plan && scheduled) after = strengthStartState(m, plan, scheduled, unit);
  } else if (before) after = applyLocal(before, m, resolvedExercise);
  if (after) writeSession(qc, after, m.type === 'startStrength' || m.type === 'startCardio');

  const effect = scheduledEffect(before, m, scheduled);
  if (effect) writeScheduled(qc, effect);

  queue.enqueue({ mutation: m, effect, resolved: resolvedExercise });
  return after;
}

export function useSessionActions() {
  const qc = useQueryClient();
  return useCallback((action: SessionAction, hint?: ExerciseDto | null) => dispatchSessionAction(qc, action, hint), [qc]);
}

/** Refreshes everything derived from sessions once the queue is empty. */
export function refreshAfterSync(qc: QueryClient) {
  for (const key of [['live'], ['open'], keys.active, ['scheduled'], ['cardioLogged'], ['activity'], keys.latestWeight]) {
    void qc.invalidateQueries({ queryKey: key });
  }
}
