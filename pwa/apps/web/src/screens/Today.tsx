import type { ScheduledWorkoutDto, SessionType, WorkoutSessionDto } from '@forge/domain';
import { Navigate } from 'react-router';
import { useOpenSession } from '../api/queries.ts';
import { useActiveProgramState } from '../app/programState.ts';
import { Spinner } from '../ui/components.tsx';

type TodayWorkout = Pick<ScheduledWorkoutDto, 'id' | 'status' | 'sessionType' | 'scheduledDate'>;

/** Session type whose open (unfinished) session the live screens resume. */
export function liveTypeOf(w: Pick<ScheduledWorkoutDto, 'sessionType'>): SessionType | null {
  return w.sessionType === 'strength' || w.sessionType === 'conditioning' ? w.sessionType : null;
}

/** Where an open live session of a scheduled workout is resumed. */
export function openSessionPath(w: Pick<ScheduledWorkoutDto, 'id' | 'sessionType'>, open: Pick<WorkoutSessionDto, 'id'>): string {
  return w.sessionType === 'conditioning' ? `/train/session/${w.id}/cardio/0` : `/train/live/${open.id}`;
}

/** First workout still to do: scheduled first, then one marked in progress. */
export function firstPending<T extends Pick<ScheduledWorkoutDto, 'status'>>(workouts: T[]): T | undefined {
  return workouts.find((w) => w.status === 'scheduled') ?? workouts.find((w) => w.status === 'inProgress');
}

export function pendingPath(workouts: TodayWorkout[]): string {
  const w = firstPending(workouts);
  return w ? `/train/session/${w.id}` : '/train';
}

/**
 * Target of the "today" shortcut. `workouts` are today's scheduled workouts;
 * `open` maps a scheduled workout id to its open live session, if any.
 */
export function resolveTodayTarget(workouts: TodayWorkout[], open: ReadonlyMap<string, Pick<WorkoutSessionDto, 'id'> | null>): string {
  for (const w of workouts) {
    const s = open.get(w.id);
    if (s) return openSessionPath(w, s);
  }
  return pendingPath(workouts);
}

/** /today (home-screen shortcut): open live session, else today's workout, else Train. */
export function TodayRedirect() {
  const program = useActiveProgramState();
  if (program.isPending && program.fetchStatus !== 'paused') return <Spinner />;
  if (program.isError || !program.data) return <Navigate to="/train" replace />;
  const workouts = program.data.on(program.data.today);
  return <Probe workouts={workouts} index={0} />;
}

/** Checks each workout for an open session in turn (hooks can't loop). */
function Probe({ workouts, index }: { workouts: ScheduledWorkoutDto[]; index: number }) {
  const w = workouts[index];
  if (!w) return <Navigate to={pendingPath(workouts)} replace />;
  const type = liveTypeOf(w);
  if (!type) return <Probe workouts={workouts} index={index + 1} />;
  return <ProbeOne key={w.id} workouts={workouts} index={index} type={type} />;
}

function ProbeOne({ workouts, index, type }: { workouts: ScheduledWorkoutDto[]; index: number; type: SessionType }) {
  const w = workouts[index]!;
  const open = useOpenSession(w.id, type);
  if (open.data) return <Navigate to={openSessionPath(w, open.data)} replace />;
  // Errors and offline without cached data count as "nothing open".
  if (open.isPending && open.fetchStatus !== 'paused') return <Spinner />;
  return <Probe workouts={workouts} index={index + 1} />;
}
