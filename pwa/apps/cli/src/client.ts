/**
 * HTTP client for the FORGE API with a saved session per profile.
 *
 * A session is stored with the server it came from and is only ever sent
 * back to that server, so pointing the CLI at another URL never leaks a
 * local cookie (or a production one) to the wrong host.
 */
import { mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

export const COOKIE = 'forge_session';

export interface Saved {
  url: string;
  cookie: string;
  email: string;
}

export class ApiError extends Error {
  readonly status: number;
  readonly code: string;
  readonly body: unknown;
  constructor(status: number, code: string, message: string, body: unknown) {
    super(message);
    this.status = status;
    this.code = code;
    this.body = body;
  }
}

/** Where sessions live: FORGE_CLI_HOME, or pwa/.forge-cli (gitignored). */
export function home(env: NodeJS.ProcessEnv = process.env): string {
  return env.FORGE_CLI_HOME || join(dirname(fileURLToPath(import.meta.url)), '..', '..', '..', '.forge-cli');
}

const file = (dir: string, profile: string) => {
  if (!/^[\w-]{1,40}$/.test(profile)) throw new Error(`Invalid profile name: ${profile}`);
  return join(dir, `${profile}.json`);
};

export function load(dir: string, profile: string): Saved | null {
  try {
    return JSON.parse(readFileSync(file(dir, profile), 'utf8')) as Saved;
  } catch {
    return null;
  }
}

export function save(dir: string, profile: string, s: Saved) {
  mkdirSync(dir, { recursive: true, mode: 0o700 });
  writeFileSync(file(dir, profile), JSON.stringify(s, null, 2) + '\n', { mode: 0o600 });
}

export function forget(dir: string, profile: string) {
  rmSync(file(dir, profile), { force: true });
}

/** Normalizes a base URL: no trailing slash, http(s) only. */
export function baseUrl(raw: string): string {
  const u = new URL(raw);
  if (u.protocol !== 'http:' && u.protocol !== 'https:') throw new Error(`Unsupported URL: ${raw}`);
  return u.origin;
}

export function isLocal(url: string): boolean {
  const h = new URL(url).hostname;
  return h === 'localhost' || h === '127.0.0.1' || h === '::1' || h === '[::1]' || h.endsWith('.localhost');
}

export class Client {
  readonly url: string;
  cookie: string | null;
  constructor(url: string, saved: Saved | null) {
    this.url = baseUrl(url);
    // A session from another server is never sent here.
    this.cookie = saved && saved.url === this.url ? saved.cookie : null;
  }

  async call<T = unknown>(method: string, path: string, body?: unknown): Promise<T> {
    if (!path.startsWith('/api/')) path = '/api/' + path.replace(/^\/+/, '');
    const headers: Record<string, string> = { accept: 'application/json' };
    if (body !== undefined) headers['content-type'] = 'application/json';
    if (this.cookie) headers.cookie = `${COOKIE}=${this.cookie}`;
    const res = await fetch(this.url + path, {
      method,
      headers,
      body: body === undefined ? undefined : JSON.stringify(body),
      redirect: 'manual',
    });
    for (const c of res.headers.getSetCookie()) {
      const m = new RegExp(`^${COOKIE}=([^;]*)`).exec(c);
      if (m) this.cookie = m[1] || null;
    }
    const text = await res.text();
    let data: unknown = null;
    if (text) {
      try {
        data = JSON.parse(text);
      } catch {
        data = text;
      }
    }
    if (!res.ok) {
      const e = (data ?? {}) as { error?: string; message?: string };
      throw new ApiError(res.status, e.error ?? `http_${res.status}`, e.message ?? res.statusText, data);
    }
    return data as T;
  }
}
