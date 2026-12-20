import type {
  ActiveProgramResponse,
  AthleteProfileInput,
  LiveSessionDto,
  ScheduledWorkoutDto,
  SessionMutation,
} from '@forge/domain';
import { readFileSync } from 'node:fs';
import postgres from 'postgres';
import { v7 as uuidv7 } from 'uuid';
import { inject } from 'vitest';

export const base = inject('forgeUrl');

/** Direct access to the server's database, for setup and assertions. */
export const sql = postgres(inject('forgeDb'), { max: 2, onnotice: () => {} });

export const profile: AthleteProfileInput = {
  displayName: 'Test',
  birthYear: 1984,
  heightCm: 174,
  experienceLevel: 'returning',
  experienceNotes: null,
  gymDaysPerWeek: 4,
  cardioBaseline: 'low',
  currentSport: null,
  injuryNotes: null,
  goals: ['strength'],
  preferredUnit: 'kg',
};

/** HTTP client bound to one user's session cookie. */
export class Client {
  cookie = '';
  email = '';

  async req<T = unknown>(
    method: 'GET' | 'POST' | 'PUT' | 'DELETE',
    url: string,
    body?: unknown,
    headers: Record<string, string> = {},
  ): Promise<{ status: number; body: T; headers: Headers }> {
    const res = await fetch(base + url, {
      method,
      headers: {
        ...(body === undefined ? {} : { 'content-type': 'application/json' }),
        ...(this.cookie ? { cookie: this.cookie } : {}),
        ...headers,
      },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
    for (const c of res.headers.getSetCookie()) {
      const m = /^forge_session=([^;]*)/.exec(c);
      if (m) this.cookie = m[1] ? `forge_session=${m[1]}` : '';
    }
    const text = await res.text();
    return { status: res.status, body: (text ? JSON.parse(text) : undefined) as T, headers: res.headers };
  }

  get = <T = unknown>(url: string) => this.req<T>('GET', url);
  post = <T = unknown>(url: string, body?: unknown) => this.req<T>('POST', url, body ?? {});
  put = <T = unknown>(url: string, body?: unknown) => this.req<T>('PUT', url, body ?? {});
  del = <T = unknown>(url: string) => this.req<T>('DELETE', url);

  async register(email = `u${uuidv7()}@example.com`) {
    const r = await this.post('/api/auth/register', { email, password: 'correct horse battery' });
    if (r.status !== 201) throw new Error(JSON.stringify(r.body));
    this.email = email;
    return email;
  }

  /** Registers and onboards with the 16-week program starting on [start]. */
  async onboard(start = '2026-10-19', overrides: Partial<AthleteProfileInput> = {}) {
    await this.register();
    const r = await this.post('/api/onboarding', {
      profile: { ...profile, ...overrides },
      initialWeightKg: 84,
      today: '2026-10-19',
      program: { blueprintKey: 'athletic_prep_16w', start },
    });
    if (r.status !== 201) throw new Error(JSON.stringify(r.body));
  }

  mutate(m: Record<string, unknown> & { type: SessionMutation['type']; sessionId: string }) {
    return this.post('/api/mutations', { id: uuidv7(), at: new Date().toISOString(), ...m });
  }

  async live(sessionId: string) {
    return (await this.get<LiveSessionDto>(`/api/sessions/${sessionId}/live`)).body;
  }
}

export const newId = () => uuidv7();

/** Calendar date `yyyy-MM-dd` of the server's UTC "today" shifted by [days]. */
export function utcDay(days = 0): string {
  const d = new Date();
  d.setUTCDate(d.getUTCDate() + days);
  return d.toISOString().slice(0, 10);
}

/** Monday of the ISO week of a `yyyy-MM-dd` date. */
export function mondayOf(date: string): string {
  const d = new Date(`${date}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() - ((d.getUTCDay() + 6) % 7));
  return d.toISOString().slice(0, 10);
}

export function addDays(date: string, days: number): string {
  const d = new Date(`${date}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() + days);
  return d.toISOString().slice(0, 10);
}

/** Scheduled workout of the active program by name and week. */
export async function scheduledByName(c: Client, name: string, week = 1): Promise<ScheduledWorkoutDto> {
  const { body } = await c.get<ActiveProgramResponse>('/api/programs/active');
  return body.schedule.find((s) => s.nameSnapshot === name && s.weekNumber === week)!;
}

/** Starts the strength session of a scheduled workout, performed on [performedOn] (default: its date). */
export async function startStrength(c: Client, name: string, week = 1, performedOn?: string): Promise<string> {
  const s = await scheduledByName(c, name, week);
  const r = await c.post<{ id: string }>('/api/sessions/strength', {
    scheduledId: s.id,
    at: new Date().toISOString(),
    performedOn: performedOn ?? s.scheduledDate,
  });
  if (r.status !== 201) throw new Error(JSON.stringify(r.body));
  return r.body.id;
}

/** Logs a set as an extra (or the next planned) set of a row; returns the HTTP response. */
export function logSet(
  c: Client,
  sessionId: string,
  sessionExerciseId: string,
  v: { weight?: number | null; unit?: 'kg' | 'lb' | null; reps?: number | null; rir?: number | null },
  extra: Record<string, unknown> = {},
) {
  return c.mutate({
    type: 'completeSet',
    sessionId,
    sessionExerciseId,
    setId: null,
    newSetId: newId(),
    weight: v.weight ?? null,
    unit: v.unit ?? null,
    reps: v.reps ?? null,
    durationSeconds: null,
    distanceMeters: null,
    ...(v.rir === undefined ? {} : { rir: v.rir }),
    ...extra,
  });
}

export interface SentMail {
  to: string[];
  subject: string;
  /** Decoded text/plain part. */
  text: string;
  raw: string;
}

function decodeQp(s: string): string {
  return Buffer.from(
    s.replace(/=\r?\n/g, '').replace(/=([0-9A-F]{2})/g, (_, h: string) => String.fromCharCode(parseInt(h, 16))),
    'latin1',
  ).toString('utf8');
}

/** Emails received by the fake SMTP server for [to], oldest first. */
export function mailsTo(to: string): SentMail[] {
  const lines = readFileSync(inject('mailFile'), 'utf8').split('\n').filter(Boolean);
  const out: SentMail[] = [];
  for (const l of lines) {
    const m = JSON.parse(l) as { to: string[]; raw: string };
    if (!m.to.includes(to.trim().toLowerCase())) continue;
    const subject = /^Subject: (.*)$/m.exec(m.raw)?.[1] ?? '';
    const encoded = /^Subject: =\?utf-8\?q\?(.*)\?=$/im.exec(m.raw.split('\r\n\r\n')[0].replace(/\r\n /g, ' '));
    const plain = /Content-Type: text\/plain[^\n]*\r\n(?:[^\r\n]+\r\n)*\r\n([\s\S]*?)\r\n--forge_/.exec(m.raw)?.[1] ?? '';
    out.push({
      to: m.to,
      subject: encoded ? decodeQp(encoded[1].replace(/_/g, ' ')) : subject,
      text: decodeQp(plain),
      raw: m.raw,
    });
  }
  return out;
}

/** Waits for the [n]th (1-based) email to [to]; the server sends in the background. */
export async function waitForMail(to: string, n = 1, timeoutMs = 5000): Promise<SentMail> {
  const end = Date.now() + timeoutMs;
  for (;;) {
    const all = mailsTo(to);
    if (all.length >= n) return all[n - 1];
    if (Date.now() > end) throw new Error(`no email ${n} for ${to}`);
    await new Promise((r) => setTimeout(r, 50));
  }
}

/** The token of the first `${PUBLIC_URL}/<path>?token=…` link in an email. */
export function mailToken(mail: SentMail, path: 'verify-email' | 'reset-password'): string {
  const m = new RegExp(`http://forge\\.test/${path}\\?token=([A-Za-z0-9_-]+)`).exec(mail.text);
  if (!m) throw new Error(`no ${path} link in:\n${mail.text}`);
  return m[1];
}

/** Turns a registered user into a coach and returns their user id. */
export async function makeCoach(c: Client): Promise<string> {
  const [u] = await sql<{ id: string }[]>`update users set is_coach = true where email = ${c.email} returning id`;
  return u!.id;
}

/** Id of an onboarded user's athlete. */
export async function athleteIdOf(c: Client): Promise<string> {
  const [a] = await sql<{ id: string }[]>`select a.id from athletes a join users u on u.id = a.user_id where u.email = ${c.email}`;
  return a!.id;
}

/** Creates a coach link directly in the database. */
export async function linkCoach(coach: Client, athlete: Client): Promise<void> {
  const [u] = await sql<{ id: string }[]>`select id from users where email = ${coach.email}`;
  const athleteId = await athleteIdOf(athlete);
  await sql`insert into coach_links (id, coach_user_id, athlete_id) values (${newId()}, ${u!.id}, ${athleteId})`;
}

export interface GroqCall {
  auth: string;
  body: {
    model: string;
    messages: { role: string; content: string }[];
    response_format: { type: string; json_schema?: { name: string; strict: boolean; schema: any } };
  } & Record<string, unknown>;
}

/** Requests received by the fake Groq server, oldest first. */
export function groqCalls(): GroqCall[] {
  return readFileSync(inject('groqFile'), 'utf8').split('\n').filter(Boolean).map((l) => JSON.parse(l) as GroqCall);
}
