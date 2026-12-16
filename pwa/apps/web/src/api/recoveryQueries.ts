import type { LocalDate, RecoveryCheckinDto, RecoveryCheckinInput, RecoveryDecisionRequest } from '@forge/domain';
import { addDays } from '@forge/domain';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { ApiError, get, post, put } from './http.ts';

export const recoveryKeys = {
  all: ['recovery'] as const,
  day: (date: LocalDate) => ['recovery', 'day', date] as const,
  recent: (from: LocalDate) => ['recovery', 'recent', from] as const,
};

/** Today's (or any day's) check-in; null when there is none. */
export const useRecoveryCheckin = (date: LocalDate) =>
  useQuery({
    queryKey: recoveryKeys.day(date),
    queryFn: async () => {
      try {
        return await get<RecoveryCheckinDto | null>(`/api/recovery/checkins/${date}`);
      } catch (e) {
        if (e instanceof ApiError && e.status === 404) return null;
        throw e;
      }
    },
  });

/** Check-ins of the last [days] days up to [date], newest first. */
export const useRecentCheckins = (date: LocalDate, days = 14) => {
  const from = addDays(date, -(days - 1));
  return useQuery({
    queryKey: recoveryKeys.recent(from),
    queryFn: () => get<RecoveryCheckinDto[]>(`/api/recovery/checkins?from=${from}`),
  });
};

function useStore(date: LocalDate) {
  const qc = useQueryClient();
  return (dto: RecoveryCheckinDto) => {
    qc.setQueryData(recoveryKeys.day(date), dto);
    void qc.invalidateQueries({ queryKey: recoveryKeys.all });
  };
}

export function useSaveCheckin(date: LocalDate) {
  const store = useStore(date);
  return useMutation({
    mutationFn: (input: RecoveryCheckinInput) => put<RecoveryCheckinDto>(`/api/recovery/checkins/${date}`, input),
    onSuccess: store,
  });
}

export function useSaveDecision(date: LocalDate) {
  const store = useStore(date);
  return useMutation({
    mutationFn: (req: RecoveryDecisionRequest) => post<RecoveryCheckinDto>(`/api/recovery/checkins/${date}/decision`, req),
    onSuccess: store,
  });
}
