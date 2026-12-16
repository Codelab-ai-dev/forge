import type {
  AssignProgramRequest,
  AthleteCoachDto,
  BlueprintSummaryDto,
  CoachAthleteDto,
  CoachInviteDto,
  CoachInvitePreviewDto,
  MeResponse,
  ProgramDto,
  StartProgramResponse,
  UserDto,
} from '@forge/domain';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { del, get, post } from './http.ts';
import { keys as baseKeys } from './queries.ts';

export const coachKeys = {
  athletes: ['coach', 'athletes'] as const,
  invites: ['coach', 'invites'] as const,
  programs: ['coach', 'programs'] as const,
  blueprints: ['coach', 'blueprints'] as const,
  myCoaches: ['athlete', 'coaches'] as const,
  preview: (code: string) => ['invite', 'preview', code] as const,
};

export const useCoachAthletes = () => useQuery({ queryKey: coachKeys.athletes, queryFn: () => get<CoachAthleteDto[]>('/api/coach/athletes') });
export const useCoachInvites = () => useQuery({ queryKey: coachKeys.invites, queryFn: () => get<CoachInviteDto[]>('/api/coach/invites') });
export const useCoachPrograms = () => useQuery({ queryKey: coachKeys.programs, queryFn: () => get<ProgramDto[]>('/api/coach/programs') });
export const useBlueprints = () =>
  useQuery({ queryKey: coachKeys.blueprints, queryFn: () => get<BlueprintSummaryDto[]>('/api/programs/blueprints'), staleTime: 3600_000 });
export const useMyCoaches = () => useQuery({ queryKey: coachKeys.myCoaches, queryFn: () => get<AthleteCoachDto[]>('/api/athlete/coaches') });

/** Invite preview: public, so it needs no session and is never cached for long. */
export const useInvitePreview = (code: string) =>
  useQuery({
    queryKey: coachKeys.preview(code),
    queryFn: () => get<CoachInvitePreviewDto>(`/api/invites/${encodeURIComponent(code)}`),
    retry: false,
    staleTime: 0,
    gcTime: 0,
  });

export function useEnableCoach() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: () => post<UserDto>('/api/coach/enable'),
    onSuccess: (user) => qc.setQueryData<MeResponse | null>(baseKeys.me, (me) => (me ? { ...me, user } : me)),
  });
}

export function useCreateInvite() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: () => post<CoachInviteDto>('/api/coach/invites'),
    onSuccess: () => qc.invalidateQueries({ queryKey: coachKeys.invites }),
  });
}

export function useRevokeInvite() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (code: string) => del<{ ok: true }>(`/api/coach/invites/${encodeURIComponent(code)}`),
    onSuccess: () => qc.invalidateQueries({ queryKey: coachKeys.invites }),
  });
}

export function useRemoveAthlete() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (athleteId: string) => del<{ ok: true }>(`/api/coach/athletes/${encodeURIComponent(athleteId)}`),
    onSuccess: () => qc.invalidateQueries({ queryKey: coachKeys.athletes }),
  });
}

export function useCreateLibraryProgram() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (req: { blueprintKey: string } | { fromProgramId: string }) => post<ProgramDto>('/api/coach/programs', req),
    onSuccess: () => qc.invalidateQueries({ queryKey: coachKeys.programs }),
  });
}

export function useAssignProgram() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ athleteId, ...req }: AssignProgramRequest & { athleteId: string }) =>
      post<StartProgramResponse>(`/api/coach/athletes/${encodeURIComponent(athleteId)}/assign`, req),
    onSuccess: () => qc.invalidateQueries({ queryKey: coachKeys.athletes }),
  });
}

export function useAcceptInvite() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (code: string) => post<AthleteCoachDto>(`/api/invites/${encodeURIComponent(code)}/accept`),
    onSuccess: () => qc.invalidateQueries({ queryKey: coachKeys.myCoaches }),
  });
}

export function useRemoveCoach() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (linkId: string) => del<{ ok: true }>(`/api/athlete/coaches/${encodeURIComponent(linkId)}`),
    onSuccess: () => qc.invalidateQueries({ queryKey: coachKeys.myCoaches }),
  });
}
