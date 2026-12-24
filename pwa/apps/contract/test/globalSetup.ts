import { execFileSync, spawn, type ChildProcess } from 'node:child_process';
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { createServer } from 'node:net';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import postgres from 'postgres';
import type { TestProject } from 'vitest/node';
import { startFakeGroq } from './fakeGroq.ts';
import { startFakePubmed } from './fakePubmed.ts';
import { startFakeSmtp } from './fakeSmtp.ts';

/**
 * Builds the Go server, creates a throwaway database on the dev Postgres
 * (DATABASE_URL or the docker-compose.dev.yml default) and starts the server
 * on a free port. Tests reach it through FORGE_URL and the database through
 * FORGE_TEST_DB.
 */
const adminUrl = process.env.DATABASE_URL ?? 'postgres://forge:forge@localhost:5433/forge';
const serverDir = fileURLToPath(new URL('../../server', import.meta.url));

function freePort(): Promise<number> {
  return new Promise((resolve, reject) => {
    const s = createServer();
    s.listen(0, '127.0.0.1', () => {
      const port = (s.address() as { port: number }).port;
      s.close(() => resolve(port));
    });
    s.on('error', reject);
  });
}

export default async function setup(project: TestProject) {
  const tmp = mkdtempSync(join(tmpdir(), 'forge-contract-'));
  const bin = join(tmp, 'forge-server');
  execFileSync('go', ['build', '-o', bin, '.'], { cwd: serverDir, stdio: 'inherit' });

  const dbName = `forge_test_${process.pid}_${Date.now()}`;
  const admin = postgres(adminUrl, { max: 1, onnotice: () => {} });
  await admin.unsafe(`create database ${dbName}`);
  const url = new URL(adminUrl);
  url.pathname = `/${dbName}`;

  // Fake SMTP server: the Go server mails it in plain text (SMTP_TLS=none); tests read mail.jsonl.
  const mailFile = join(tmp, 'mail.jsonl');
  writeFileSync(mailFile, '');
  const smtp = await startFakeSmtp(mailFile);

  // Fake Groq: every request it receives is appended to groq.jsonl.
  const groqFile = join(tmp, 'groq.jsonl');
  writeFileSync(groqFile, '');
  const groq = await startFakeGroq(groqFile);

  // Fake PubMed E-utilities: the server runs one weekly science sync at start against it.
  const pubmedFile = join(tmp, 'pubmed.jsonl');
  writeFileSync(pubmedFile, '');
  const pubmed = await startFakePubmed(pubmedFile);

  const port = await freePort();
  const child: ChildProcess = spawn(bin, [], {
    env: {
      ...process.env,
      DATABASE_URL: url.toString(),
      PORT: String(port),
      HOST: '127.0.0.1',
      COOKIE_SECURE: 'false',
      ALLOW_REGISTRATION: 'true',
      RATE_LIMIT: 'false',
      WEB_DIR: join(tmp, 'web'),
      // Web Push on, with plain-http endpoints so a local fake push service can receive.
      VAPID_SUBJECT: 'mailto:test@example.com',
      PUSH_ALLOW_INSECURE_ENDPOINTS: 'true',
      SMTP_HOST: '127.0.0.1',
      SMTP_PORT: String(smtp.port),
      SMTP_TLS: 'none',
      SMTP_FROM: 'FORGE <no-reply@forge.test>',
      PUBLIC_URL: 'http://forge.test',
      SCIENCE_SYNC: 'true',
      PUBMED_BASE_URL: `http://127.0.0.1:${pubmed.port}`,
      GROQ_API_KEY: 'test',
      GROQ_BASE_URL: `http://127.0.0.1:${groq.port}`,
      AI_DAILY_LIMIT: '5',
    },
    stdio: ['ignore', 'inherit', 'inherit'],
  });
  const teardown = async () => {
    if (child.exitCode == null) {
      child.kill('SIGTERM');
      await new Promise((r) => child.once('exit', r));
    }
    smtp.server.close();
    groq.server.close();
    pubmed.server.close();
    await admin.unsafe(`drop database if exists ${dbName} with (force)`);
    await admin.end();
    rmSync(tmp, { recursive: true, force: true });
  };
  const base = `http://127.0.0.1:${port}`;
  for (let i = 0; ; i++) {
    try {
      if ((await fetch(`${base}/api/health`)).ok) break;
    } catch {}
    if (i > 100 || child.exitCode != null) {
      await teardown();
      throw new Error('Go server did not start');
    }
    await new Promise((r) => setTimeout(r, 100));
  }
  project.provide('forgeUrl', base);
  project.provide('forgeDb', url.toString());
  project.provide('mailFile', mailFile);
  project.provide('groqFile', groqFile);
  project.provide('pubmedFile', pubmedFile);
  return teardown;
}

declare module 'vitest' {
  export interface ProvidedContext {
    forgeUrl: string;
    forgeDb: string;
    mailFile: string;
    groqFile: string;
    pubmedFile: string;
  }
}
