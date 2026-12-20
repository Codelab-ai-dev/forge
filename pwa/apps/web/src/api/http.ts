import { COACH_ATHLETE_HEADER, type ApiErrorBody, type ValidationIssue } from '@forge/domain';

/** The server answered with an error status. */
export class ApiError extends Error {
  readonly status: number;
  readonly code: string;
  /** Structured validation problem, when the server sent one. */
  readonly issue: ValidationIssue | null;

  constructor(status: number, body: ApiErrorBody | null) {
    super(body?.message ?? `HTTP ${status}`);
    this.issue = body?.issue ?? null;
    this.status = status;
    this.code = body?.error ?? 'http_error';
  }

  /** Retrying the same request later will not help. */
  get permanent(): boolean {
    return this.status >= 400 && this.status < 500 && ![401, 408, 429].includes(this.status);
  }
}

/** The request never reached the server (offline, DNS, timeout). */
export class NetworkError extends Error {
  constructor(cause: unknown) {
    super('Network unavailable', { cause });
  }
}

/**
 * A write was attempted while viewing an athlete as their coach. It extends
 * NetworkError so the offline queue keeps its items and retries later instead
 * of dropping them as refused.
 */
export class CoachReadOnlyError extends NetworkError {
  constructor() {
    super(null);
    this.message = 'Coach view is read-only';
  }
}

const TIMEOUT_MS = 15_000;

// ── Acting as an athlete (coach read-only view) ─────────────────────────────

let actingAthleteId: string | null = null;

/** Athlete being viewed by the coach; null outside the coach's athlete screens. */
export const getActingAthleteId = () => actingAthleteId;
export const setActingAthleteId = (id: string | null) => {
  actingAthleteId = id;
};

/** Endpoints of the coach's own account: never scoped to the viewed athlete. */
const UNSCOPED_PREFIXES = ['/api/auth/', '/api/coach/', '/api/invites', '/api/athlete/coaches', '/api/push/'];

export function isActingScoped(path: string): boolean {
  return !UNSCOPED_PREFIXES.some((p) => path.startsWith(p));
}

/**
 * Extra headers for a request while [acting] is set: the read-as-athlete
 * header on scoped GETs. Scoped writes are refused before leaving the device.
 */
export function actingHeaders(method: string, path: string, acting: string | null): Record<string, string> {
  if (acting == null || !isActingScoped(path)) return {};
  if (method !== 'GET') throw new CoachReadOnlyError();
  return { [COACH_ATHLETE_HEADER]: acting };
}

export async function api<T>(
  method: 'GET' | 'POST' | 'PUT' | 'DELETE',
  path: string,
  body?: unknown,
  headers: Record<string, string> = {},
  timeoutMs: number = TIMEOUT_MS,
): Promise<T> {
  const extra = { ...actingHeaders(method, path, actingAthleteId), ...headers };
  let res: Response;
  try {
    res = await fetch(path, {
      method,
      credentials: 'same-origin',
      headers: {
        accept: 'application/json',
        ...(body === undefined ? {} : { 'content-type': 'application/json' }),
        ...extra,
      },
      body: body === undefined ? undefined : JSON.stringify(body),
      signal: AbortSignal.timeout(timeoutMs),
    });
  } catch (e) {
    throw new NetworkError(e);
  }
  const text = await res.text();
  const json = text ? JSON.parse(text) : null;
  if (!res.ok) throw new ApiError(res.status, json as ApiErrorBody | null);
  return json as T;
}

export const get = <T>(path: string) => api<T>('GET', path);
export const post = <T>(path: string, body: unknown = {}) => api<T>('POST', path, body);
export const put = <T>(path: string, body: unknown) => api<T>('PUT', path, body);
export const del = <T>(path: string) => api<T>('DELETE', path);

/** GET as a linked athlete with an explicit header (for unscoped paths such as /api/auth/me). */
export const getAs = <T>(path: string, athleteId: string) => api<T>('GET', path, undefined, { [COACH_ATHLETE_HEADER]: athleteId });
