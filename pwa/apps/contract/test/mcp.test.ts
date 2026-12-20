import { createHash, randomBytes } from 'node:crypto';
import type { ProgramDocument, ProgramDto } from '@forge/domain';
import { beforeAll, describe, expect, test } from 'vitest';
import { base, Client } from './helpers.ts';

const RESOURCE = 'http://forge.test/mcp';
const REDIRECT = 'https://assistant.example/oauth/callback';

const b64url = (b: Buffer) => b.toString('base64url');
function pkce() {
  const verifier = b64url(randomBytes(32));
  return { verifier, challenge: b64url(createHash('sha256').update(verifier).digest()) };
}

async function form(path: string, fields: Record<string, string>) {
  const res = await fetch(base + path, { method: 'POST', headers: { 'content-type': 'application/x-www-form-urlencoded' }, body: new URLSearchParams(fields) });
  const text = await res.text();
  return { status: res.status, body: text ? JSON.parse(text) : undefined, headers: res.headers };
}

async function register(redirectUris = [REDIRECT]) {
  const res = await fetch(base + '/oauth/register', {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ client_name: 'Asistente de prueba', redirect_uris: redirectUris, grant_types: ['authorization_code', 'refresh_token'] }),
  });
  return { status: res.status, body: await res.json() };
}

/** Runs the whole authorization code flow for an onboarded client and returns the tokens. */
async function connect(c: Client, scope = 'forge.read forge.drafts') {
  const { body: reg } = await register();
  const { verifier, challenge } = pkce();
  const params = { clientId: reg.client_id, redirectUri: REDIRECT, responseType: 'code', codeChallenge: challenge, codeChallengeMethod: 'S256', scope, state: 'xyz', resource: RESOURCE };
  const r = await c.post<{ redirectTo: string }>('/api/oauth/authorize', { ...params, approve: true });
  expect(r.status).toBe(200);
  const code = new URL(r.body.redirectTo).searchParams.get('code')!;
  const t = await form('/oauth/token', { grant_type: 'authorization_code', code, code_verifier: verifier, client_id: reg.client_id, redirect_uri: REDIRECT, resource: RESOURCE });
  expect(t.status).toBe(200);
  return t.body as { access_token: string; refresh_token: string; scope: string };
}

let rpcId = 0;
async function rpc(token: string | null, method: string, params: object = {}) {
  const res = await fetch(base + '/mcp', {
    method: 'POST',
    headers: {
      'content-type': 'application/json',
      accept: 'application/json, text/event-stream',
      'mcp-protocol-version': '2025-11-25',
      ...(token ? { authorization: `Bearer ${token}` } : {}),
    },
    body: JSON.stringify({ jsonrpc: '2.0', id: ++rpcId, method, params }),
  });
  const text = await res.text();
  return { status: res.status, headers: res.headers, body: text.startsWith('{') ? JSON.parse(text) : text };
}

async function tool(token: string, name: string, args: object = {}) {
  const r = await rpc(token, 'tools/call', { name, arguments: args });
  expect(r.status).toBe(200);
  const result = r.body.result;
  return { isError: result.isError === true, text: result.content[0].text as string, json: () => JSON.parse(result.content[0].text) };
}

describe('discovery', () => {
  test('metadata points the resource to this server', async () => {
    const pr = await (await fetch(base + '/.well-known/oauth-protected-resource/mcp')).json();
    expect(pr).toMatchObject({ resource: RESOURCE, authorization_servers: ['http://forge.test'], scopes_supported: ['forge.read', 'forge.drafts'] });
    const as = await (await fetch(base + '/.well-known/oauth-authorization-server')).json();
    expect(as).toMatchObject({
      issuer: 'http://forge.test',
      authorization_endpoint: 'http://forge.test/oauth/authorize',
      token_endpoint: 'http://forge.test/oauth/token',
      registration_endpoint: 'http://forge.test/oauth/register',
      code_challenge_methods_supported: ['S256'],
    });
  });

  test('the MCP endpoint asks for a token and says where to get one, with CORS', async () => {
    const r = await rpc(null, 'tools/list');
    expect(r.status).toBe(401);
    expect(r.headers.get('www-authenticate')).toContain('resource_metadata="http://forge.test/.well-known/oauth-protected-resource/mcp"');
    expect(r.headers.get('access-control-allow-origin')).toBe('*');
    const pre = await fetch(base + '/mcp', { method: 'OPTIONS' });
    expect(pre.status).toBe(204);
    expect((await rpc('forge_at_nope', 'tools/list')).status).toBe(401);
  });
});

describe('registration and authorization', () => {
  test('client registration accepts safe redirect URIs only', async () => {
    const ok = await register([REDIRECT, 'http://127.0.0.1:9999/cb', 'cursor://anysphere/cb']);
    expect(ok.status).toBe(201);
    expect(ok.body).toMatchObject({ client_name: 'Asistente de prueba', token_endpoint_auth_method: 'none' });
    expect(ok.body.client_id).toMatch(/^fc_/);
    expect((await register(['http://evil.example/cb'])).status).toBe(400);
    expect((await register(['javascript:alert(1)'])).status).toBe(400);
    expect((await register([])).status).toBe(400);
  });

  test('the consent screen describes the client; denying and bad requests go back to it', async () => {
    const c = new Client();
    await c.onboard();
    const { body: reg } = await register();
    const { challenge } = pkce();
    const q = new URLSearchParams({ client_id: reg.client_id, redirect_uri: REDIRECT, response_type: 'code', code_challenge: challenge, code_challenge_method: 'S256', state: 's1' });
    const d = await c.get<{ clientName: string; redirectHost: string; scopes: string[] }>(`/api/oauth/authorize?${q}`);
    expect(d.body).toEqual({ clientName: 'Asistente de prueba', redirectHost: 'https://assistant.example', scopes: ['forge.read', 'forge.drafts'] });
    // Unknown client or foreign redirect: shown to the user, never redirected.
    expect((await c.get(`/api/oauth/authorize?${new URLSearchParams({ ...Object.fromEntries(q), client_id: 'fc_nope' })}`)).status).toBe(400);
    expect((await c.get(`/api/oauth/authorize?${new URLSearchParams({ ...Object.fromEntries(q), redirect_uri: 'https://evil.example/cb' })}`)).status).toBe(400);
    const params = { clientId: reg.client_id, redirectUri: REDIRECT, responseType: 'code', codeChallenge: challenge, codeChallengeMethod: 'S256', state: 's1' };
    const deny = await c.post<{ redirectTo: string }>('/api/oauth/authorize', { ...params, approve: false });
    expect(Object.fromEntries(new URL(deny.body.redirectTo).searchParams)).toMatchObject({ error: 'access_denied', state: 's1' });
    const plain = await c.post<{ redirectTo: string }>('/api/oauth/authorize', { ...params, codeChallengeMethod: 'plain', approve: true });
    expect(new URL(plain.body.redirectTo).searchParams.get('error')).toBe('invalid_request');
    // Approving needs a signed-in user.
    expect((await new Client().post('/api/oauth/authorize', { ...params, approve: true })).status).toBe(401);
  });

  test('codes need the right verifier and work once; refresh tokens rotate', async () => {
    const c = new Client();
    await c.onboard();
    const { body: reg } = await register();
    const { verifier, challenge } = pkce();
    const r = await c.post<{ redirectTo: string }>('/api/oauth/authorize', {
      clientId: reg.client_id, redirectUri: REDIRECT, responseType: 'code', codeChallenge: challenge, codeChallengeMethod: 'S256', state: 'st', approve: true,
    });
    const url = new URL(r.body.redirectTo);
    expect(url.searchParams.get('state')).toBe('st');
    expect(url.searchParams.get('iss')).toBe('http://forge.test');
    const code = url.searchParams.get('code')!;
    const exchange = (v: string) => form('/oauth/token', { grant_type: 'authorization_code', code, code_verifier: v, client_id: reg.client_id, redirect_uri: REDIRECT });
    expect((await exchange(pkce().verifier)).body.error).toBe('invalid_grant');
    // A wrong attempt consumes the code.
    expect((await exchange(verifier)).body.error).toBe('invalid_grant');

    const t = await connect(c);
    expect(t.scope).toBe('forge.read forge.drafts');
    const next = await form('/oauth/token', { grant_type: 'refresh_token', refresh_token: t.refresh_token });
    expect(next.status).toBe(200);
    expect(next.headers.get('cache-control')).toBe('no-store');
    expect((await form('/oauth/token', { grant_type: 'refresh_token', refresh_token: t.refresh_token })).body.error).toBe('invalid_grant');
    expect((await rpc(next.body.access_token, 'tools/list')).status).toBe(200);
    // Revoking ends the connection.
    expect((await form('/oauth/revoke', { token: next.body.refresh_token })).status).toBe(200);
    expect((await rpc(next.body.access_token, 'tools/list')).status).toBe(401);
    expect((await form('/oauth/token', { grant_type: 'password' })).body.error).toBe('unsupported_grant_type');
  });
});

describe('tools', () => {
  let c: Client;
  let token: string;
  beforeAll(async () => {
    c = new Client();
    await c.onboard();
    token = (await connect(c)).access_token;
  });

  test('initialize and list the tools', async () => {
    const init = await rpc(token, 'initialize', { protocolVersion: '2025-11-25', capabilities: {}, clientInfo: { name: 'test', version: '1' } });
    expect(init.status).toBe(200);
    expect(init.body.result.serverInfo.name).toBe('forge');
    expect(init.body.result.instructions).toContain('create_program_draft');
    const list = await rpc(token, 'tools/list');
    const names = list.body.result.tools.map((t: { name: string }) => t.name);
    expect(names).toEqual(expect.arrayContaining(['get_profile', 'get_current_program', 'get_program', 'get_workout_plan', 'get_training_history',
      'get_weekly_progress', 'get_exercise_progress', 'get_recovery_checkins', 'get_body_weight', 'list_exercises', 'list_programs', 'create_program_draft']));
    const ro = list.body.result.tools.find((t: { name: string }) => t.name === 'get_profile');
    expect(ro.annotations.readOnlyHint).toBe(true);
  });

  test('read the profile, program, schedule, workout plan and library', async () => {
    const me = (await tool(token, 'get_profile')).json();
    expect(me.athlete.experienceLevel).toBe('returning');
    expect(JSON.stringify(me)).not.toContain('@example.com');
    const cur = (await tool(token, 'get_current_program', { from: '2026-10-19', to: '2026-10-25' })).json();
    expect(cur.program.status).toBe('active');
    expect(cur.schedule.length).toBeGreaterThan(0);
    expect(cur.schedule.every((w: { scheduledDate: string }) => w.scheduledDate >= '2026-10-19' && w.scheduledDate <= '2026-10-25')).toBe(true);
    const plan = await tool(token, 'get_workout_plan', { id: cur.schedule.find((w: { sessionType: string }) => w.sessionType === 'strength').id });
    expect(plan.isError).toBe(false);
    const prog = (await tool(token, 'get_program', { id: cur.program.id })).json();
    expect(prog.program.templates.length).toBeGreaterThan(0);
    expect(Object.values(prog.exerciseNames)).toContain('Sentadilla con barra');
    const lib = (await tool(token, 'list_exercises')).json();
    expect(lib.exercises.some((e: { category: string }) => e.category === 'plyometric')).toBe(true);
    for (const name of ['get_training_history', 'get_weekly_progress', 'get_exercise_progress', 'get_recovery_checkins', 'get_body_weight', 'list_programs', 'list_program_templates']) {
      expect((await tool(token, name)).isError, name).toBe(false);
    }
    expect((await tool(token, 'get_current_program', { from: 'ayer' })).isError).toBe(true);
  });

  test('create a draft that leaves the current program alone', async () => {
    const before = (await c.get<ProgramDto[]>('/api/programs')).body;
    const active = before.find((p) => p.status === 'active')!;
    const doc = (await c.get<ProgramDocument>(`/api/programs/${active.id}/document`)).body;
    const r = await tool(token, 'create_program_draft', { program: { ...doc, name: 'Propuesta del asistente' } });
    expect(r.isError, r.text).toBe(false);
    const out = r.json();
    expect(out.previewUrl).toBe(`http://forge.test/programs/${out.programId}/preview`);
    const after = (await c.get<ProgramDto[]>('/api/programs')).body;
    expect(after.find((p) => p.id === out.programId)).toMatchObject({ name: 'Propuesta del asistente', status: 'draft' });
    expect(after.find((p) => p.id === active.id)!.status).toBe('active');
    const bad = await tool(token, 'create_program_draft', { program: { ...doc, durationWeeks: 0 } });
    expect(bad.isError).toBe(true);
    const foreign = await tool(token, 'create_program_draft', {
      program: { ...doc, templates: [{ ...doc.templates[0], exercises: [{ ...doc.templates[0].exercises[0], exerciseId: '01a00000-0000-7000-8000-000000000000' }] }] },
    });
    expect(foreign.isError).toBe(true);
  });

  test('a read-only connection cannot create drafts', async () => {
    const ro = await connect(c, 'forge.read');
    expect(ro.scope).toBe('forge.read');
    const active = (await c.get<ProgramDto[]>('/api/programs')).body.find((p) => p.status === 'active')!;
    const doc = (await c.get<ProgramDocument>(`/api/programs/${active.id}/document`)).body;
    const r = await tool(ro.access_token, 'create_program_draft', { program: doc });
    expect(r.isError).toBe(true);
    expect(r.text).toContain('only read');
  });

  test("another athlete's token never sees this athlete's data", async () => {
    const other = new Client();
    await other.onboard();
    const otherToken = (await connect(other)).access_token;
    const mine = (await tool(token, 'get_current_program')).json().program.id;
    const r = await tool(otherToken, 'get_program', { id: mine });
    expect(r.isError).toBe(true);
    expect((await tool(otherToken, 'get_current_program')).json().program.id).not.toBe(mine);
  });
});

describe('personal keys and connections', () => {
  test('create, use, list and delete', async () => {
    const c = new Client();
    await c.onboard();
    await connect(c);
    const k = await c.post<{ token: string; connection: { id: string; name: string; kind: string } }>('/api/mcp/keys', { name: 'Muse' });
    expect(k.status).toBe(201);
    expect(k.body.token).toMatch(/^forge_pat_/);
    expect(k.body.connection).toMatchObject({ name: 'Muse', kind: 'key' });
    expect((await tool(k.body.token, 'get_profile')).isError).toBe(false);
    const list = await c.get<{ id: string; kind: string; lastUsedAt: string | null }[]>('/api/mcp/connections');
    expect(list.body.map((x) => x.kind).sort()).toEqual(['key', 'oauth']);
    expect(list.body.every((x) => x.lastUsedAt != null)).toBe(true);
    // The token itself is never listed.
    expect(JSON.stringify(list.body)).not.toContain(k.body.token);
    expect((await new Client().get('/api/mcp/connections')).status).toBe(401);
    const stranger = new Client();
    await stranger.onboard();
    expect((await stranger.del(`/api/mcp/connections/${k.body.connection.id}`)).status).toBe(404);
    expect((await c.del(`/api/mcp/connections/${k.body.connection.id}`)).status).toBe(200);
    expect((await rpc(k.body.token, 'tools/list')).status).toBe(401);
    expect((await c.post('/api/mcp/keys', { name: '' })).status).toBe(400);
  });
});
