/**
 * Commands of the development CLI. Every command goes through the HTTP API
 * with the same rules the app follows; nothing writes to the database.
 */
import { randomBytes, randomUUID } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { parseArgs } from 'node:util';
import type {
  ActiveProgramResponse,
  BlueprintSummaryDto,
  LiveSessionDto,
  MeResponse,
  MutationResponse,
  OnboardingRequest,
} from '@forge/domain';
import { ApiError, Client, forget, home, isLocal, load, save } from './client.ts';

export interface Io {
  out: (line: string) => void;
  err: (line: string) => void;
  env: NodeJS.ProcessEnv;
  /** Asks for a secret without echoing it; null when there is no terminal. */
  secret: (prompt: string) => Promise<string | null>;
  /** Reads all of standard input (for `--data -`). */
  stdin: () => Promise<string>;
}

export const HELP = `forge: development CLI for the FORGE API

Usage: pnpm forge <command> [options]

Account
  login <email>              Sign in (password: --password, FORGE_PASSWORD or prompt)
  logout                     Sign out and forget the saved session
  whoami                     Show the signed-in user and athlete
  demo                       Create a local demo account with a program and sign in
      --blueprint <key>      Program to start (default: first built-in one)
      --start <date>         Program start date (default: Monday of this week)
      --email <email>        Address to register (default: random @forge.local)

Training
  blueprints                 List the built-in programs
  week [--date <date>]       Scheduled workouts of the week containing the date
  session start <scheduledId> [--date <date>]
                             Open a strength session for a scheduled workout
  session show <sessionId>   Exercises and sets of a session
  session discard <sessionId>
                             Discard an open session

Other
  health                     Check the server is up
  api <METHOD> <path> [--data <json>|@file|-]
                             Raw API call with the saved session

Options
  --url <url>                Server (default: FORGE_URL, the saved session's, or http://localhost:3000)
  --profile <name>           Saved session to use (default: FORGE_PROFILE or "default")
  --json                     Print the API response as JSON
  -h, --help                 Show this help
`;

const options = {
  url: { type: 'string' },
  profile: { type: 'string' },
  json: { type: 'boolean' },
  help: { type: 'boolean', short: 'h' },
  password: { type: 'string' },
  blueprint: { type: 'string' },
  start: { type: 'string' },
  email: { type: 'string' },
  date: { type: 'string' },
  data: { type: 'string' },
  'allow-remote': { type: 'boolean' },
} as const;

/** Calendar date in the machine's time zone, as the app computes it. */
export function localToday(now = new Date()): string {
  const p = (n: number) => String(n).padStart(2, '0');
  return `${now.getFullYear()}-${p(now.getMonth() + 1)}-${p(now.getDate())}`;
}

const DATE = /^\d{4}-\d{2}-\d{2}$/;
function checkDate(v: string, flag: string): string {
  if (!DATE.test(v) || Number.isNaN(Date.parse(v + 'T00:00:00Z'))) throw new UsageError(`${flag} must be a date like 2026-12-28`);
  return v;
}

/** Monday of the ISO week containing the date. */
export function monday(date: string): string {
  const d = new Date(date + 'T00:00:00Z');
  d.setUTCDate(d.getUTCDate() - ((d.getUTCDay() + 6) % 7));
  return d.toISOString().slice(0, 10);
}

const addDays = (date: string, n: number) => {
  const d = new Date(date + 'T00:00:00Z');
  d.setUTCDate(d.getUTCDate() + n);
  return d.toISOString().slice(0, 10);
};

export class UsageError extends Error {}

const range = (min: number | null, max: number | null) =>
  min == null && max == null ? '' : min === max || max == null ? String(min) : min == null ? String(max) : `${min}-${max}`;

/** Runs one command line; returns the process exit code. */
export async function run(argv: string[], io: Io): Promise<number> {
  let parsed;
  try {
    parsed = parseArgs({ args: argv, options, allowPositionals: true, strict: true });
  } catch (e) {
    io.err((e as Error).message);
    io.err('Run "pnpm forge --help" for usage.');
    return 2;
  }
  const { values: o, positionals: pos } = parsed;
  if (o.help || pos.length === 0 || pos[0] === 'help') {
    io.out(HELP);
    return 0;
  }

  const dir = home(io.env);
  const profile = o.profile || io.env.FORGE_PROFILE || 'default';
  const saved = load(dir, profile);
  const url = o.url || io.env.FORGE_URL || saved?.url || 'http://localhost:3000';
  const api = new Client(url, saved);
  const print = (data: unknown, human: () => void) => (o.json ? io.out(JSON.stringify(data, null, 2)) : human());
  const keep = (email: string) => {
    if (!api.cookie) throw new Error('The server did not return a session cookie');
    save(dir, profile, { url: api.url, cookie: api.cookie, email });
  };
  const signedIn = () => {
    if (!api.cookie) throw new UsageError(`Not signed in to ${api.url} (profile "${profile}"). Run "pnpm forge login <email>" or "pnpm forge demo".`);
  };

  try {
    const [cmd, ...rest] = pos;
    switch (cmd) {
      case 'health': {
        const r = await api.call('GET', '/api/health');
        print(r, () => io.out(`${api.url} is up`));
        return 0;
      }

      case 'login': {
        const email = rest[0];
        if (!email) throw new UsageError('Usage: pnpm forge login <email>');
        const password = o.password ?? io.env.FORGE_PASSWORD ?? (await io.secret(`Password for ${email}: `));
        if (!password) throw new UsageError('No password: pass --password, set FORGE_PASSWORD or run in a terminal.');
        const r = await api.call('POST', '/api/auth/login', { email, password });
        keep(email);
        print(r, () => io.out(`Signed in to ${api.url} as ${email} (profile "${profile}")`));
        return 0;
      }

      case 'logout': {
        if (api.cookie) {
          try {
            await api.call('POST', '/api/auth/logout');
          } catch (e) {
            if (!(e instanceof ApiError)) throw e;
          }
        }
        forget(dir, profile);
        print({ ok: true }, () => io.out(`Signed out (profile "${profile}")`));
        return 0;
      }

      case 'whoami': {
        signedIn();
        const me = await api.call<MeResponse>('GET', '/api/auth/me');
        print(me, () => {
          io.out(`${me.user.email}${me.user.emailVerified ? '' : ' (unverified)'} · ${api.url}`);
          io.out(me.athlete ? `Athlete: ${me.athlete.displayName} · ${me.athlete.gymDaysPerWeek} gym days/week` : 'No athlete profile yet');
        });
        return 0;
      }

      case 'demo': {
        if (!isLocal(api.url) && !o['allow-remote'])
          throw new UsageError(`Refusing to create a demo account on ${api.url}: demo is for local servers (pass --allow-remote to override).`);
        const start = o.start ? checkDate(o.start, '--start') : monday(localToday());
        const email = o.email ?? `demo-${randomBytes(4).toString('hex')}@forge.local`;
        const password = randomBytes(12).toString('base64url');
        const fresh = new Client(api.url, null);
        await fresh.call('POST', '/api/auth/register', { email, password, locale: 'es' });
        // Programs are listed to signed-in users only.
        const blueprints = await fresh.call<BlueprintSummaryDto[]>('GET', '/api/programs/blueprints');
        const bp = o.blueprint ? blueprints.find((b) => b.key === o.blueprint) : blueprints[0];
        if (!bp)
          throw new UsageError(
            `Unknown blueprint "${o.blueprint}" (account ${email} was created without a program). Known: ${blueprints.map((b) => b.key).join(', ')}`,
          );
        const body: OnboardingRequest = {
          profile: {
            displayName: 'Demo',
            birthYear: 1992,
            heightCm: 176,
            experienceLevel: 'intermediate',
            experienceNotes: null,
            gymDaysPerWeek: bp.strengthDaysPerWeek,
            cardioBaseline: 'moderate',
            currentSport: null,
            injuryNotes: null,
            goals: ['strength', 'hypertrophy'],
            preferredUnit: 'kg',
          },
          initialWeightKg: 78,
          today: localToday(),
          program: { blueprintKey: bp.key, start },
        };
        await fresh.call('POST', '/api/onboarding', body);
        if (!fresh.cookie) throw new Error('The server did not return a session cookie');
        save(dir, profile, { url: fresh.url, cookie: fresh.cookie, email });
        const result = { email, password, url: fresh.url, profile, blueprint: bp.key, start };
        print(result, () => {
          io.out(`Created ${email} on ${fresh.url}`);
          io.out(`Password: ${password}`);
          io.out(`Program: ${bp.name}, starting ${start}`);
          io.out(`Signed in (profile "${profile}")`);
        });
        return 0;
      }

      case 'blueprints': {
        signedIn();
        const list = await api.call<BlueprintSummaryDto[]>('GET', '/api/programs/blueprints');
        print(list, () => {
          for (const b of list) io.out(`${b.key.padEnd(24)} ${b.durationWeeks}w · ${b.strengthDaysPerWeek} days · ${b.name}`);
        });
        return 0;
      }

      case 'week': {
        signedIn();
        const from = monday(o.date ? checkDate(o.date, '--date') : localToday());
        const to = addDays(from, 6);
        let active: ActiveProgramResponse | null;
        try {
          active = await api.call<ActiveProgramResponse | null>('GET', '/api/programs/active');
        } catch (e) {
          if (e instanceof ApiError && e.status === 404) active = null;
          else throw e;
        }
        if (!active) {
          print(null, () => io.out('No active program'));
          return 0;
        }
        const days = active.schedule.filter((s) => s.scheduledDate >= from && s.scheduledDate <= to);
        print(days, () => {
          io.out(`${active.program.name} · ${from} → ${to}`);
          if (days.length === 0) io.out('Nothing scheduled this week');
          for (const s of days) io.out(`${s.scheduledDate}  ${s.status.padEnd(10)} ${s.sessionType.padEnd(12)} ${s.nameSnapshot}  ${s.id}`);
        });
        return 0;
      }

      case 'session': {
        signedIn();
        const [sub, id] = rest;
        if (!id || !['start', 'show', 'discard'].includes(sub ?? ''))
          throw new UsageError('Usage: pnpm forge session start <scheduledId> | show <sessionId> | discard <sessionId>');
        if (sub === 'start') {
          const performedOn = o.date ? checkDate(o.date, '--date') : localToday();
          const r = await api.call<{ id: string }>('POST', '/api/sessions/strength', {
            scheduledId: id,
            at: new Date().toISOString(),
            performedOn,
          });
          print(r, () => {
            io.out(`Started session ${r.id}`);
            io.out(`Open it at ${api.url.replace(':3000', ':5180')}/train/live/${r.id}`);
          });
          return 0;
        }
        if (sub === 'show') {
          const live = await api.call<LiveSessionDto>('GET', `/api/sessions/${encodeURIComponent(id)}/live`);
          print(live, () => {
            const s = live.session;
            io.out(`${s.nameSnapshot} · ${s.performedOn} · ${s.status}`);
            for (const ex of live.exercises) {
              const r = ex.row;
              const done = ex.sets.filter((x) => x.status === 'completed').length;
              io.out(`  ${r.nameSnapshot}  ${r.targetSets ?? '?'}×${range(r.targetRepsMin, r.targetRepsMax)}  ${done}/${ex.sets.length} done`);
              for (const x of ex.sets)
                if (x.status === 'completed') io.out(`    #${x.setNumber} ${x.weight ?? '-'}${x.unit} × ${x.reps ?? '-'}`);
            }
          });
          return 0;
        }
        const r = await api.call<MutationResponse>('POST', '/api/mutations', {
          id: randomUUID(),
          at: new Date().toISOString(),
          sessionId: id,
          type: 'discard',
        });
        print(r, () => io.out(`Discarded session ${id}`));
        return 0;
      }

      case 'api': {
        const [method, path] = rest;
        if (!method || !path) throw new UsageError('Usage: pnpm forge api <METHOD> <path> [--data <json>|@file|-]');
        let body: unknown;
        if (o.data !== undefined) {
          const raw = o.data === '-' ? await io.stdin() : o.data.startsWith('@') ? readFileSync(o.data.slice(1), 'utf8') : o.data;
          try {
            body = JSON.parse(raw);
          } catch {
            throw new UsageError('--data must be valid JSON');
          }
        }
        const r = await api.call(method.toUpperCase(), path, body);
        io.out(JSON.stringify(r, null, 2));
        return 0;
      }

      default:
        throw new UsageError(`Unknown command "${cmd}". Run "pnpm forge --help".`);
    }
  } catch (e) {
    if (e instanceof UsageError) {
      io.err(e.message);
      return 2;
    }
    if (e instanceof ApiError) {
      if (o.json) io.out(JSON.stringify(e.body ?? { error: e.code }, null, 2));
      io.err(`${e.status} ${e.code}: ${e.message}`);
      if (e.status === 401) io.err('The saved session expired or is missing: sign in again.');
      return 1;
    }
    const cause = (e as { cause?: { code?: string } }).cause;
    if (cause?.code === 'ECONNREFUSED') {
      io.err(`Cannot reach ${api.url}. Is the server running? (pnpm dev)`);
      return 1;
    }
    io.err((e as Error).message);
    return 1;
  }
}
