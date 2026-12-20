import {
  programBlueprints,
  today,
  type BlueprintSummaryDto,
  type ProgramDetailResponse,
  type ProgramDocument,
  type ProgramDto,
  type SaveProgramRequest,
} from '@forge/domain';
import { useMutation, useQuery, useQueryClient, type QueryClient } from '@tanstack/react-query';
import { get, post, put, del } from './http.ts';
import { keys } from './queries.ts';

export const programKeys = {
  blueprints: ['blueprints'] as const,
  document: (id: string) => ['programDocument', id] as const,
};

/** Built-in programs as summaries, computed locally (used when the server cannot answer). */
export function bundledBlueprints(): BlueprintSummaryDto[] {
  return Object.values(programBlueprints).map((build) => {
    const b = build();
    return {
      key: b.key,
      name: b.name,
      description: b.description,
      durationWeeks: b.durationWeeks,
      strengthDaysPerWeek: b.templates.filter((t) => t.type === 'strength').length,
      goals: b.goals,
    };
  });
}

/** Built-in programs; falls back to the ones bundled with the app when offline or not served yet. */
export const useBlueprints = () =>
  useQuery({
    queryKey: programKeys.blueprints,
    queryFn: async () => {
      try {
        const list = await get<BlueprintSummaryDto[]>('/api/programs/blueprints');
        return list.length > 0 ? list : bundledBlueprints();
      } catch {
        return bundledBlueprints();
      }
    },
    staleTime: 3600_000,
    placeholderData: bundledBlueprints,
  });

/**
 * Document being edited. Always fetched fresh and never kept: the editor owns a
 * local copy, so a refetch must not replace it, and drafts are not persisted.
 */
export const useProgramDocument = (id: string) =>
  useQuery({
    queryKey: programKeys.document(id),
    queryFn: () => get<ProgramDocument>(`/api/programs/${id}/document`),
    networkMode: 'online',
    staleTime: Infinity,
    gcTime: 0,
    retry: false,
    refetchOnWindowFocus: false,
    refetchOnReconnect: false,
  });

/** Everything that depends on a program's content or list. */
export async function invalidateProgramData(qc: QueryClient, id?: string) {
  await Promise.all([
    qc.invalidateQueries({ queryKey: keys.programs }),
    qc.invalidateQueries({ queryKey: keys.active }),
    qc.invalidateQueries({ queryKey: ['scheduled'] }),
    qc.invalidateQueries({ queryKey: ['plan'] }),
    qc.invalidateQueries({ queryKey: ['coach'] }),
    id ? qc.invalidateQueries({ queryKey: keys.program(id) }) : Promise.resolve(),
  ]);
}

export function useSaveProgram(id: string) {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (document: ProgramDocument) =>
      put<ProgramDetailResponse>(`/api/programs/${id}/document`, { document, today: today() } satisfies SaveProgramRequest),
    onSuccess: () => invalidateProgramData(qc, id),
  });
}

export function useDuplicateProgram() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (v: { id: string; name: string }) => post<ProgramDto>(`/api/programs/${v.id}/duplicate`, { name: v.name }),
    onSuccess: () => invalidateProgramData(qc),
  });
}

export function useArchiveProgram() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => post<ProgramDto>(`/api/programs/${id}/archive`),
    onSuccess: (_, id) => invalidateProgramData(qc, id),
  });
}

/** Deletes a draft that was never started (discarding an AI program). */
export function useDeleteDraft() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => del<{ ok: boolean }>(`/api/programs/${id}`),
    onSuccess: () => invalidateProgramData(qc),
  });
}

export function useCreateDraft() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (blueprintKey: string) => post<ProgramDto>('/api/programs/drafts', { blueprintKey }),
    onSuccess: () => invalidateProgramData(qc),
  });
}
