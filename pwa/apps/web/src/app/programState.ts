import {
  computeProgress,
  summarizeAdherence,
  today as todayDate,
  type ActiveProgramResponse,
  type LocalDate,
  type ProgramProgress,
  type ScheduledWorkoutDto,
} from '@forge/domain';
import type { UseQueryResult } from '@tanstack/react-query';
import { useMemo } from 'react';
import { useActiveProgram } from '../api/queries.ts';

/** Active program plus the progress derived from the device's "today". */
export interface ActiveProgramState extends ActiveProgramResponse {
  progress: ProgramProgress;
  today: LocalDate;
  week: (n: number) => ScheduledWorkoutDto[];
  on: (d: LocalDate) => ScheduledWorkoutDto[];
  currentWeekAdherence: () => ReturnType<typeof summarizeAdherence>;
}

export function deriveProgramState(data: ActiveProgramResponse, today: LocalDate): ActiveProgramState | null {
  const { program, phases, schedule } = data;
  if (!program.startDate) return null;
  const progress = computeProgress({
    start: program.startDate,
    durationWeeks: program.durationWeeks,
    phases: phases.map((p) => ({ number: p.phaseNumber, name: p.name, startWeek: p.startWeek, endWeek: p.endWeek })),
    schedule: schedule.map((s) => ({ id: s.id, date: s.scheduledDate, status: s.status, name: s.nameSnapshot, weekNumber: s.weekNumber })),
    today,
  });
  const byDate = [...schedule].sort((a, b) => (a.scheduledDate < b.scheduledDate ? -1 : a.scheduledDate > b.scheduledDate ? 1 : 0));
  const week = (n: number) => byDate.filter((s) => s.weekNumber === n);
  return {
    ...data,
    progress,
    today,
    week,
    on: (d) => byDate.filter((s) => s.scheduledDate === d),
    currentWeekAdherence: () =>
      summarizeAdherence(
        (progress.currentWeek == null ? [] : week(progress.currentWeek)).map((s) => ({
          date: s.scheduledDate,
          status: s.status,
          rescheduled: s.scheduledDate !== s.originalDate,
        })),
        today,
      ),
  };
}

/** Query of the active program with derived state; data is null without one. */
export function useActiveProgramState(): UseQueryResult<ActiveProgramState | null> {
  const query = useActiveProgram();
  const today = todayDate();
  const derived = useMemo(
    () => (query.data === undefined ? undefined : query.data === null ? null : deriveProgramState(query.data, today)),
    [query.data, today],
  );
  return { ...query, data: derived } as UseQueryResult<ActiveProgramState | null>;
}
