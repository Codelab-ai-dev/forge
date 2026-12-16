import type {
  AddWeightRequest,
  ExerciseProgressDto,
  ExerciseProgressSummaryDto,
  HistorySessionDto,
  LocalDate,
  MeasurementDto,
  WeeklyProgressDto,
} from '@forge/domain';
import { today } from '@forge/domain';
import { useInfiniteQuery, useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { HISTORY_PAGE, nextHistoryCursor, type HistoryCursor } from '../screens/progress/helpers.ts';
import { del, get, post } from './http.ts';
import { keys as baseKeys } from './queries.ts';

export const progressKeys = {
  weekly: (weeks: number) => ['progress', 'weekly', weeks] as const,
  exercises: ['progress', 'exercises'] as const,
  exercise: (id: string) => ['progress', 'exercise', id] as const,
  history: ['history', 'sessions'] as const,
  /** Prefix of every measurement list. */
  measurements: ['measurements'] as const,
  measurementsFrom: (from: LocalDate | null) => ['measurements', from] as const,
};

export const useWeekly = (weeks = 12) =>
  useQuery({
    queryKey: progressKeys.weekly(weeks),
    // The current week follows the athlete's local calendar, not the server's UTC date.
    queryFn: () => get<WeeklyProgressDto[]>(`/api/progress/weekly?weeks=${weeks}&today=${today()}`),
  });

export const useExerciseSummaries = () =>
  useQuery({ queryKey: progressKeys.exercises, queryFn: () => get<ExerciseProgressSummaryDto[]>('/api/progress/exercises') });

export const useExerciseProgress = (id: string) =>
  useQuery({ queryKey: progressKeys.exercise(id), queryFn: () => get<ExerciseProgressDto>(`/api/progress/exercises/${encodeURIComponent(id)}`) });

/** Finished sessions, newest first, paged by the last item's date and id. */
export const useHistory = () =>
  useInfiniteQuery({
    queryKey: progressKeys.history,
    initialPageParam: undefined as HistoryCursor | undefined,
    queryFn: ({ pageParam }) => {
      const q = new URLSearchParams({ limit: String(HISTORY_PAGE) });
      if (pageParam) {
        q.set('before', pageParam.before);
        q.set('beforeId', pageParam.beforeId);
      }
      return get<HistorySessionDto[]>(`/api/history/sessions?${q}`);
    },
    getNextPageParam: (last) => nextHistoryCursor(last),
  });

/** Weighings oldest first; [from] limits the range. */
export const useMeasurements = (from: LocalDate | null = null) =>
  useQuery({
    queryKey: progressKeys.measurementsFrom(from),
    queryFn: () => get<MeasurementDto[]>(`/api/athlete/measurements${from ? `?from=${from}` : ''}`),
  });

function useRefreshWeights() {
  const qc = useQueryClient();
  return () =>
    Promise.all([
      qc.invalidateQueries({ queryKey: baseKeys.latestWeight }),
      qc.invalidateQueries({ queryKey: progressKeys.measurements }),
    ]);
}

export function useAddWeight() {
  const refresh = useRefreshWeights();
  return useMutation({
    mutationFn: (req: AddWeightRequest) => post<MeasurementDto>('/api/athlete/measurements', req),
    onSuccess: refresh,
  });
}

export function useDeleteWeight() {
  const refresh = useRefreshWeights();
  return useMutation({
    mutationFn: (id: string) => del<{ ok: true }>(`/api/athlete/measurements/${encodeURIComponent(id)}`),
    onSuccess: refresh,
  });
}
