import type { PushConfigDto, PushPayload } from '@forge/domain';
import {
  type KeyObject,
  createCipheriv,
  createDecipheriv,
  createECDH,
  createPublicKey,
  hkdfSync,
  randomBytes,
  verify,
} from 'node:crypto';
import { type IncomingHttpHeaders, type Server, createServer } from 'node:http';
import type { AddressInfo } from 'node:net';
import { afterAll, beforeAll, beforeEach, describe, expect, test } from 'vitest';
import { Client, logSet, newId, sql, startStrength } from './helpers.ts';

// ── A fake push service plus the receiving side of RFC 8291 ─────────────────

interface Received {
  path: string;
  headers: IncomingHttpHeaders;
  body: Buffer;
}

let service: Server;
let origin: string;
let received: Received[] = [];
let respondWith = 201;

beforeAll(async () => {
  service = createServer((req, res) => {
    const chunks: Buffer[] = [];
    req.on('data', (c) => chunks.push(c));
    req.on('end', () => {
      received.push({ path: req.url!, headers: req.headers, body: Buffer.concat(chunks) });
      res.statusCode = respondWith;
      res.end();
    });
  });
  await new Promise<void>((r) => service.listen(0, '127.0.0.1', r));
  origin = `http://127.0.0.1:${(service.address() as AddressInfo).port}`;
});

afterAll(() => new Promise((r) => service.close(r)));

beforeEach(() => {
  received = [];
  respondWith = 201;
});

const b64u = (b: Buffer) => b.toString('base64url');
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));

async function waitFor(cond: () => boolean, ms = 6000) {
  const end = Date.now() + ms;
  while (!cond() && Date.now() < end) await sleep(50);
}

interface Device {
  endpoint: string;
  ecdh: ReturnType<typeof createECDH>;
  auth: Buffer;
  body: { endpoint: string; keys: { p256dh: string; auth: string }; locale: 'es' | 'en' };
}

function device(locale: 'es' | 'en' = 'es'): Device {
  const e = createECDH('prime256v1');
  e.generateKeys();
  const auth = randomBytes(16);
  const endpoint = `${origin}/push/${newId()}`;
  return { endpoint, ecdh: e, auth, body: { endpoint, keys: { p256dh: b64u(e.getPublicKey()), auth: b64u(auth) }, locale } };
}

/** RFC 8291 section 3.4 / RFC 8188 decryption as the user agent does it. */
function decryptPush(d: Device, msg: Buffer): PushPayload {
  const salt = msg.subarray(0, 16);
  const rs = msg.readUInt32BE(16);
  const idlen = msg[20];
  const asPublic = msg.subarray(21, 21 + idlen);
  const body = msg.subarray(21 + idlen);
  expect(rs).toBe(4096);
  expect(idlen).toBe(65);
  const secret = d.ecdh.computeSecret(asPublic);
  const info = Buffer.concat([Buffer.from('WebPush: info\0'), d.ecdh.getPublicKey(), asPublic]);
  const ikm = Buffer.from(hkdfSync('sha256', secret, d.auth, info, 32));
  const cek = Buffer.from(hkdfSync('sha256', ikm, salt, 'Content-Encoding: aes128gcm\0', 16));
  const nonce = Buffer.from(hkdfSync('sha256', ikm, salt, 'Content-Encoding: nonce\0', 12));
  const dec = createDecipheriv('aes-128-gcm', cek, nonce);
  dec.setAuthTag(body.subarray(body.length - 16));
  const plain = Buffer.concat([dec.update(body.subarray(0, body.length - 16)), dec.final()]);
  expect(plain[plain.length - 1]).toBe(2); // last-record delimiter
  return JSON.parse(plain.subarray(0, plain.length - 1).toString('utf8'));
}

/** Checks the VAPID Authorization header (RFC 8292) against the server's public key. */
function checkVapid(r: Received, publicKey: string) {
  const m = /^vapid t=([\w-]+)\.([\w-]+)\.([\w-]+), k=([\w-]+)$/.exec(String(r.headers.authorization));
  expect(m, String(r.headers.authorization)).not.toBeNull();
  const [, h, c, s, k] = m!;
  expect(k).toBe(publicKey);
  expect(JSON.parse(Buffer.from(h, 'base64url').toString())).toEqual({ typ: 'JWT', alg: 'ES256' });
  const claims = JSON.parse(Buffer.from(c, 'base64url').toString());
  expect(claims.aud).toBe(origin);
  expect(claims.sub).toBe('mailto:test@example.com');
  const now = Date.now() / 1000;
  expect(claims.exp).toBeGreaterThan(now);
  expect(claims.exp).toBeLessThanOrEqual(now + 12 * 3600 + 5);
  const point = Buffer.from(publicKey, 'base64url');
  expect(point.length).toBe(65);
  const key: KeyObject = createPublicKey({
    key: { kty: 'EC', crv: 'P-256', x: b64u(point.subarray(1, 33)), y: b64u(point.subarray(33)) },
    format: 'jwk',
  });
  const sig = Buffer.from(s, 'base64url');
  expect(sig.length).toBe(64);
  expect(verify('sha256', Buffer.from(`${h}.${c}`), { key, dsaEncoding: 'ieee-p1363' }, sig)).toBe(true);
}

let c: Client;

beforeEach(async () => {
  c = new Client();
  await c.onboard('2026-10-19');
});

const subscribe = (d: Device, client = c) => client.post('/api/push/subscriptions', d.body);

/** Starts a strength session whose rest, after the first set, ends `inMs` from now. */
async function sessionWithRest(inMs: number) {
  const id = await startStrength(c, 'Lower Body A');
  const squat = (await c.live(id)).exercises[0];
  expect(squat.row.targetRestSeconds).toBe(150);
  const at = new Date(Date.now() - 150_000 + inMs).toISOString();
  expect((await logSet(c, id, squat.row.id, { weight: 60, reps: 12 }, { at })).status).toBe(200);
  return id;
}

describe('config and access', () => {
  test('config is public and carries the VAPID public key', async () => {
    const anon = new Client();
    const r = await anon.get<PushConfigDto>('/api/push/config');
    expect(r.status).toBe(200);
    expect(r.body.enabled).toBe(true);
    expect(Buffer.from(r.body.publicKey!, 'base64url').length).toBe(65);
    expect((await anon.get<PushConfigDto>('/api/push/config')).body).toEqual(r.body); // stable
  });

  test('the key is persisted in the database', async () => {
    const cfg = (await c.get<PushConfigDto>('/api/push/config')).body;
    const [row] = await sql`select value from server_keys where name = 'vapid_private_key'`;
    expect(Buffer.from(row.value, 'base64url').length).toBe(32);
    const ecdh = createECDH('prime256v1');
    ecdh.setPrivateKey(Buffer.from(row.value, 'base64url'));
    expect(b64u(ecdh.getPublicKey())).toBe(cfg.publicKey);
  });

  test('subscribe, remove and test need a session', async () => {
    const anon = new Client();
    const d = device();
    for (const [url, body] of [
      ['/api/push/subscriptions', d.body],
      ['/api/push/subscriptions/remove', { endpoint: d.endpoint }],
      ['/api/push/test', {}],
    ] as const) {
      const r = await anon.post(url, body);
      expect(r.status, url).toBe(401);
      expect(r.body).toMatchObject({ error: 'unauthorized' });
    }
  });
});

describe('subscriptions', () => {
  test('subscribe answers 201 and upserts by endpoint', async () => {
    const d = device('es');
    const r = await subscribe(d);
    expect(r.status).toBe(201);
    expect(r.body).toEqual({ ok: true });
    const again = await subscribe({ ...d, body: { ...d.body, locale: 'en' } });
    expect(again.status).toBe(201);
    const rows = await sql`select locale from push_subscriptions where endpoint = ${d.endpoint}`;
    expect(rows.map((x) => x.locale)).toEqual(['en']);
  });

  test('validation refuses bad requests with 400 invalid_request', async () => {
    const d = device();
    const bad: Record<string, unknown>[] = [
      { ...d.body, endpoint: 'https://' + 'a'.repeat(2000) },
      { ...d.body, endpoint: 'not a url' },
      { ...d.body, endpoint: '/relative' },
      { ...d.body, endpoint: 'ftp://example.com/x' },
      { ...d.body, endpoint: 42 },
      { ...d.body, keys: { ...d.body.keys, p256dh: b64u(randomBytes(64)) } },
      { ...d.body, keys: { ...d.body.keys, p256dh: b64u(Buffer.concat([Buffer.from([3]), randomBytes(64)])) } },
      { ...d.body, keys: { ...d.body.keys, auth: b64u(randomBytes(15)) } },
      { ...d.body, keys: { ...d.body.keys, auth: '***' } },
      { ...d.body, keys: { p256dh: d.body.keys.p256dh } },
      { ...d.body, keys: null },
      { ...d.body, locale: 'fr' },
      { endpoint: d.endpoint, keys: d.body.keys },
    ];
    for (const b of bad) {
      const r = await c.post('/api/push/subscriptions', b);
      expect(r.status, JSON.stringify(b).slice(0, 120)).toBe(400);
      expect(r.body).toMatchObject({ error: 'invalid_request' });
    }
    expect((await c.post('/api/push/subscriptions/remove', {})).status).toBe(400);
    expect((await c.post('/api/push/subscriptions/remove', { endpoint: 7 })).status).toBe(400);
    expect((await sql`select 1 from push_subscriptions where endpoint = ${d.endpoint}`).length).toBe(0);
  });

  test('remove is idempotent and only touches the caller’s own endpoint', async () => {
    const d = device();
    await subscribe(d);
    const other = new Client();
    await other.onboard('2026-10-19');
    expect((await other.post('/api/push/subscriptions/remove', { endpoint: d.endpoint })).body).toEqual({ ok: true });
    expect((await sql`select 1 from push_subscriptions where endpoint = ${d.endpoint}`).length).toBe(1);
    for (let i = 0; i < 2; i++) {
      const r = await c.post('/api/push/subscriptions/remove', { endpoint: d.endpoint });
      expect(r.status).toBe(200);
      expect(r.body).toEqual({ ok: true });
    }
    expect((await sql`select 1 from push_subscriptions where endpoint = ${d.endpoint}`).length).toBe(0);
    expect((await c.post('/api/push/subscriptions/remove', { endpoint: `${origin}/never` })).status).toBe(200);
  });

  test('an endpoint subscribed by another user is re-assigned to the caller', async () => {
    const d = device();
    const other = new Client();
    await other.onboard('2026-10-19');
    await subscribe(d, other);
    await subscribe(d, c);
    const rows = await sql`select u.email from push_subscriptions p join users u on u.id = p.user_id where p.endpoint = ${d.endpoint}`;
    expect(rows.length).toBe(1);
    // The previous owner no longer gets pushes to it.
    expect((await other.post<{ sent: number }>('/api/push/test')).body).toEqual({ sent: 0 });
    expect((await c.post<{ sent: number }>('/api/push/test')).body).toEqual({ sent: 1 });
  });
});

describe('delivery', () => {
  test('test push is signed with VAPID and encrypted for the device', async () => {
    const cfg = (await c.get<PushConfigDto>('/api/push/config')).body;
    const es = device('es');
    const en = device('en');
    await subscribe(es);
    await subscribe(en);
    const r = await c.post<{ sent: number }>('/api/push/test');
    expect(r.status).toBe(200);
    expect(r.body).toEqual({ sent: 2 });
    expect(received.length).toBe(2);
    for (const [d, want] of [
      [es, { title: 'Avisos activados', body: 'Así te avisaremos cuando termine el descanso.' }],
      [en, { title: 'Alerts are on', body: "This is how you'll be told your rest is over." }],
    ] as const) {
      const got = received.find((x) => x.path === new URL(d.endpoint).pathname)!;
      expect(got.headers).toMatchObject({
        ttl: '120',
        urgency: 'high',
        'content-encoding': 'aes128gcm',
        'content-type': 'application/octet-stream',
      });
      checkVapid(got, cfg.publicKey!);
      expect(decryptPush(d, got.body)).toEqual({ ...want, tag: 'forge-test', url: '/profile' });
    }
    const [row] = await sql`select count(*)::int as n from push_subscriptions where user_id = (select user_id from push_subscriptions where endpoint = ${es.endpoint}) and last_success_at is not null`;
    expect(row.n).toBe(2);
  });

  test('a 404/410 from the push service deletes the subscription; other errors keep it', async () => {
    const d = device();
    await subscribe(d);
    respondWith = 500;
    expect((await c.post('/api/push/test')).body).toEqual({ sent: 0 });
    expect((await sql`select 1 from push_subscriptions where endpoint = ${d.endpoint}`).length).toBe(1);
    for (const status of [410, 404]) {
      await subscribe(d);
      respondWith = status;
      expect((await c.post('/api/push/test')).body).toEqual({ sent: 0 });
      expect((await sql`select 1 from push_subscriptions where endpoint = ${d.endpoint}`).length, String(status)).toBe(0);
    }
  });

  test('a rest that ends sends exactly one forge-rest push with the session url', async () => {
    const d = device('en');
    await subscribe(d);
    const id = await sessionWithRest(2000);
    await sleep(1000);
    expect(received.length).toBe(0); // not before it ends
    await waitFor(() => received.length > 0);
    expect(received.length).toBe(1);
    expect(decryptPush(d, received[0].body)).toEqual({
      title: 'Rest is over',
      body: 'Lower Body A: tap to continue with your next set.',
      tag: 'forge-rest',
      url: `/train/live/${id}`,
    });
    await sleep(2500);
    expect(received.length).toBe(1); // never repeated for the same rest end
    const [s] = await sql`select rest_alert_for = rest_ends_at as done from workout_sessions where id = ${id}`;
    expect(s.done).toBe(true);
  });

  test('es locale gets Spanish texts', async () => {
    const d = device('es');
    await subscribe(d);
    const id = await sessionWithRest(1500);
    await waitFor(() => received.length > 0);
    expect(decryptPush(d, received[0].body)).toMatchObject({
      title: 'Descanso terminado',
      body: 'Lower Body A: toca para seguir con la siguiente serie.',
      url: `/train/live/${id}`,
    });
  });

  test('clearing the rest cancels the push', async () => {
    await subscribe(device());
    const id = await sessionWithRest(2500);
    await c.mutate({ type: 'clearRest', sessionId: id });
    await sleep(4000);
    expect(received.length).toBe(0);
  });

  test('pausing the rest cancels the push; resuming schedules a new one', async () => {
    const d = device();
    await subscribe(d);
    const id = await sessionWithRest(3000);
    await c.mutate({ type: 'toggleRestPause', sessionId: id });
    await sleep(4000);
    expect(received.length).toBe(0);
    await c.mutate({ type: 'toggleRestPause', sessionId: id }); // ~2 s left
    await waitFor(() => received.length > 0);
    await sleep(1500);
    expect(received.length).toBe(1);
  });

  test('adjusting the rest moves the push: exactly one, at the new time', async () => {
    await subscribe(device());
    const id = await sessionWithRest(2000);
    await c.mutate({ type: 'adjustRest', sessionId: id, deltaSeconds: 3 }); // now ends in ~5 s
    await sleep(3200);
    expect(received.length).toBe(0); // the old time passed silently
    await waitFor(() => received.length > 0);
    expect(received.length).toBe(1);
    await sleep(1500);
    expect(received.length).toBe(1);
  });

  test('a finished session does not send', async () => {
    await subscribe(device());
    const id = await sessionWithRest(2500);
    const r = await c.mutate({ type: 'finishStrength', sessionId: id });
    expect(r.status).toBe(200);
    await sleep(3800);
    expect(received.length).toBe(0);
  });

  test('a rest that ended long ago is not announced', async () => {
    await subscribe(device());
    const id = await startStrength(c, 'Lower Body A');
    const squat = (await c.live(id)).exercises[0];
    const at = new Date(Date.now() - 150_000 - 5 * 60_000).toISOString(); // ended 5 min ago
    await logSet(c, id, squat.row.id, { weight: 60, reps: 12 }, { at });
    await sleep(2500);
    expect(received.length).toBe(0);
  });
});
