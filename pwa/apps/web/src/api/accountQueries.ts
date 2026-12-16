import type { AccountExport, AuthConfigDto, ImportResultDto } from '@forge/domain';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { useCallback } from 'react';
import { ApiError, get, NetworkError, post } from './http.ts';
import { keys } from './queries.ts';
import { filenameFromDisposition } from '../lib/accountFiles.ts';
import { queue } from '../offline/queue.ts';

export const authConfigKey = ['authConfig'] as const;

export const useAuthConfig = () => useQuery({ queryKey: authConfigKey, queryFn: () => get<AuthConfigDto>('/api/auth/config') });

/** Drops local state after the session ends on the server (reset, delete). Keeps the offline queue unless asked. */
export function useEndSession() {
  const qc = useQueryClient();
  return useCallback(
    (opts?: { clearQueue?: boolean }) => {
      if (opts?.clearQueue) queue.clear();
      qc.clear();
      qc.setQueryData(keys.me, null);
    },
    [qc],
  );
}

/** fetch with credentials, a custom timeout and the same error types as http.ts. */
async function rawFetch(path: string, init: RequestInit, timeoutMs: number): Promise<Response> {
  let res: Response;
  try {
    res = await fetch(path, { credentials: 'same-origin', ...init, signal: AbortSignal.timeout(timeoutMs) });
  } catch (e) {
    throw new NetworkError(e);
  }
  if (!res.ok) {
    let body = null;
    try {
      body = JSON.parse(await res.text());
    } catch {
      /* not JSON */
    }
    throw new ApiError(res.status, body);
  }
  return res;
}

/** Downloads the account export and hands the file to the browser. */
export async function downloadExport(format: 'json' | 'csv'): Promise<string> {
  const res = await rawFetch(`/api/account/export?format=${format}`, { headers: { accept: format === 'json' ? 'application/json' : 'text/csv' } }, 120_000);
  const blob = await res.blob();
  const name = filenameFromDisposition(res.headers.get('content-disposition'), `forge-export.${format}`);
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = name;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 10_000);
  return name;
}

/** Restore can carry up to 20 MB: allow two minutes. */
export async function importAccount(data: AccountExport): Promise<ImportResultDto> {
  const res = await rawFetch(
    '/api/account/import',
    { method: 'POST', headers: { 'content-type': 'application/json', accept: 'application/json' }, body: JSON.stringify(data) },
    120_000,
  );
  return (await res.json()) as ImportResultDto;
}

export const sendVerification = (locale: string) => post<{ ok: true }>('/api/auth/verify/send', { locale });
