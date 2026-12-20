import type { AiAnalysisDto, AiConfigDto, AiLocale, AiProgramRequest, ProgramDto } from '@forge/domain';
import { useMutation, useQuery, useQueryClient, type QueryClient } from '@tanstack/react-query';
import { api, get, post } from './http.ts';
import { invalidateProgramData } from './programQueries.ts';

export const aiKeys = {
  config: ['ai', 'config'] as const,
  session: (sessionId: string) => ['ai', 'session', sessionId] as const,
  week: (weekStart: string) => ['ai', 'week', weekStart] as const,
  weekList: ['ai', 'weeks'] as const,
};

/** The server gives up after 80 s (aiBudget in ai.go): wait a little longer, so its answer is never missed. */
export const AI_TIMEOUT_MS = 90_000;
const generate = <T>(path: string, body: unknown) => api<T>('POST', path, body, {}, AI_TIMEOUT_MS);

export const useAiConfig = () =>
  useQuery({ queryKey: aiKeys.config, queryFn: () => get<AiConfigDto>('/api/ai/config'), staleTime: 60_000, retry: false });

/** Stored summary of a finished session, or null. */
export const useSessionSummary = (sessionId: string, enabled = true) =>
  useQuery({ queryKey: aiKeys.session(sessionId), queryFn: () => get<AiAnalysisDto | null>(`/api/ai/sessions/${sessionId}/summary`), enabled });

/** Stored report of the week starting on [weekStart] (a Monday), or null. */
export const useWeeklyReport = (weekStart: string, enabled = true) =>
  useQuery({ queryKey: aiKeys.week(weekStart), queryFn: () => get<AiAnalysisDto | null>(`/api/ai/weekly/${weekStart}`), enabled });

/** Stored weekly reports, newest week first. */
export const useWeeklyReports = (enabled = true) =>
  useQuery({ queryKey: aiKeys.weekList, queryFn: () => get<AiAnalysisDto[]>('/api/ai/weekly'), enabled });

const refreshConfig = (qc: QueryClient) => qc.invalidateQueries({ queryKey: aiKeys.config });

export function useGenerateSessionSummary(sessionId: string) {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (locale: AiLocale) => generate<AiAnalysisDto>(`/api/ai/sessions/${sessionId}/summary`, { locale }),
    onSuccess: (analysis) => {
      qc.setQueryData(aiKeys.session(sessionId), analysis);
      void refreshConfig(qc);
    },
    // A failed attempt may still have used the quota check; a quota or consent error changes the config.
    onError: () => void refreshConfig(qc),
  });
}

export function useGenerateWeekly(weekStart: string) {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (locale: AiLocale) => generate<AiAnalysisDto>(`/api/ai/weekly/${weekStart}`, { locale }),
    onSuccess: (analysis) => {
      qc.setQueryData(aiKeys.week(weekStart), analysis);
      void qc.invalidateQueries({ queryKey: aiKeys.weekList });
      void refreshConfig(qc);
    },
    onError: () => void refreshConfig(qc),
  });
}

export function useGenerateProgram() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (req: AiProgramRequest) => generate<ProgramDto>('/api/ai/program', req),
    onSuccess: (program) => {
      void invalidateProgramData(qc, program.id);
      void refreshConfig(qc);
    },
    onError: () => void refreshConfig(qc),
  });
}

export function useSetConsent() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (consent: boolean) => post<AiConfigDto>('/api/ai/consent', { consent }),
    onSuccess: (config) => qc.setQueryData(aiKeys.config, config),
  });
}
