import { createServer, type IncomingMessage, type Server, type ServerResponse } from 'node:http';
import { mkdtempSync, readFileSync, rmSync, statSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { Client, load, save } from '../src/client.ts';
import { localToday, monday, run, type Io } from '../src/commands.ts';

type Handler = (req: IncomingMessage, body: string, res: ServerResponse) => void;
let server: Server;
let url = '';
let handler: Handler = (_q, _b, res) => res.end();
const seen: { method: string; path: string; cookie?: string; body: string }[] = [];

beforeAll(async () => {
  server = createServer((req, res) => {
    let body = '';
    req.on('data', (c) => (body += c));
    req.on('end', () => {
      seen.push({ method: req.method!, path: req.url!, cookie: req.headers.cookie, body });
      res.setHeader('content-type', 'application/json');
      handler(req, body, res);
    });
  });
  await new Promise<void>((r) => server.listen(0, '127.0.0.1', r));
  const a = server.address();
  url = `http://127.0.0.1:${typeof a === 'object' && a ? a.port : 0}`;
});
afterAll(() => new Promise<void>((r) => server.close(() => r())));

let dir = '';
beforeEach(() => {
  dir = mkdtempSync(join(tmpdir(), 'forge-cli-'));
  seen.length = 0;
});
afterEach(() => rmSync(dir, { recursive: true, force: true }));

function io(extra: Partial<Io> = {}) {
  const out: string[] = [];
  const err: string[] = [];
  const value: Io = {
    out: (l) => out.push(l),
    err: (l) => err.push(l),
    env: { FORGE_CLI_HOME: dir },
    secret: async () => null,
    stdin: async () => '',
    ...extra,
  };
  return { io: value, out, err };
}

describe('dates', () => {
  it('finds the Monday of the ISO week', () => {
    expect(monday('2026-12-27')).toBe('2026-12-21'); // Sunday
    expect(monday('2026-12-21')).toBe('2026-12-21'); // Monday
    expect(monday('2027-01-01')).toBe('2026-12-28'); // across the year
  });
  it('formats the local calendar date', () => {
    expect(localToday(new Date(2026, 0, 5, 23, 30))).toBe('2026-01-05');
  });
});

describe('saved sessions', () => {
  it('never sends a session to another server', async () => {
    handler = (_q, _b, res) => res.end('{}');
    const c = new Client(url, { url: 'http://localhost:3000', cookie: 'secret', email: 'a@b.c' });
    await c.call('GET', '/api/health');
    expect(seen[0].cookie).toBeUndefined();
  });

  it('stores the session file readable by the owner only', () => {
    save(dir, 'p', { url, cookie: 'c', email: 'e' });
    expect(statSync(join(dir, 'p.json')).mode & 0o777).toBe(0o600);
    expect(load(dir, 'p')?.cookie).toBe('c');
  });

  it('rejects profile names that could escape the folder', () => {
    expect(() => save(dir, '../x', { url, cookie: 'c', email: 'e' })).toThrow(/profile/);
  });
});

describe('commands', () => {
  it('signs in and keeps the cookie for later calls', async () => {
    handler = (req, _b, res) => {
      if (req.url === '/api/auth/login') res.setHeader('set-cookie', 'forge_session=abc; Path=/; HttpOnly');
      res.end(req.url === '/api/auth/me' ? JSON.stringify({ user: { email: 'a@b.c', emailVerified: true }, athlete: null }) : '{}');
    };
    const a = io();
    expect(await run(['login', 'a@b.c', '--password', 'pw', '--url', url], a.io)).toBe(0);
    expect(JSON.parse(seen[0].body)).toEqual({ email: 'a@b.c', password: 'pw' });
    expect(JSON.parse(readFileSync(join(dir, 'default.json'), 'utf8')).cookie).toBe('abc');

    const b = io();
    expect(await run(['whoami'], b.io)).toBe(0);
    expect(seen[1].cookie).toBe('forge_session=abc');
    expect(b.out.join('\n')).toContain('a@b.c');
  });

  it('asks to sign in instead of calling the API without a session', async () => {
    const a = io();
    expect(await run(['week', '--url', url], a.io)).toBe(2);
    expect(a.err[0]).toMatch(/Not signed in/);
    expect(seen).toHaveLength(0);
  });

  it('refuses to create demo accounts on a remote server', async () => {
    const a = io();
    expect(await run(['demo', '--url', 'https://forge.example'], a.io)).toBe(2);
    expect(a.err[0]).toMatch(/local servers/);
  });

  it('reports API errors with their code and exits 1', async () => {
    handler = (_q, _b, res) => {
      res.statusCode = 409;
      res.end(JSON.stringify({ error: 'session_closed', message: 'Session is closed' }));
    };
    save(dir, 'default', { url, cookie: 'abc', email: 'e' });
    const a = io();
    expect(await run(['session', 'discard', 'x'], a.io)).toBe(1);
    expect(a.err[0]).toBe('409 session_closed: Session is closed');
    expect(JSON.parse(seen[0].body)).toMatchObject({ sessionId: 'x', type: 'discard' });
  });

  it('sends raw API calls with a JSON body', async () => {
    handler = (_q, body, res) => res.end(body);
    const a = io();
    expect(await run(['api', 'post', 'recovery/checkins/2026-12-27/decision', '--data', '{"decision":"rest"}', '--url', url], a.io)).toBe(0);
    expect(seen[0]).toMatchObject({ method: 'POST', path: '/api/recovery/checkins/2026-12-27/decision' });
    expect(JSON.parse(a.out[0])).toEqual({ decision: 'rest' });
  });

  it('rejects unknown commands and bad flags with exit 2', async () => {
    expect(await run(['nope'], io().io)).toBe(2);
    expect(await run(['week', '--wat'], io().io)).toBe(2);
    expect(await run(['week', '--date', '2026-02-30x', '--url', url], io().io)).toBe(2);
  });
});
