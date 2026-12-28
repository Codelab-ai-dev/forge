# FORGE PWA

Web version (installable PWA) of FORGE, at parity with the Android app: onboarding, dashboard, calendar, session plan, live session with rest timer, cardio timer, profile, programs and exercise library.

```
pwa/
├── packages/domain   Pure TypeScript: periodization, calendar, progress, clocks, seeds and the HTTP contract
├── apps/server       Go (net/http + pgx) + PostgreSQL: accounts, programs, sessions; serves the built PWA
├── apps/contract     Black-box HTTP tests of the Go server against the contract in packages/domain
└── apps/web          React 19 + React Router + TanStack Query + vite-plugin-pwa
```

The Flutter app in `../lib` is not changed. Texts come from its ARB files (`pnpm i18n:sync`) plus web-only keys in `apps/web/src/i18n/web.{es,en}.json`.

## Development

Requirements: Go 1.27, Node 24, pnpm 11, Docker.

```bash
cd pwa
pnpm install
cp .env.example .env          # DATABASE_URL to the local Postgres
pnpm db:up                    # Postgres 17 on 127.0.0.1:5433
pnpm dev                      # Go API at :3000 and web at http://localhost:5180 (proxies /api)
```

Checks:

```bash
pnpm typecheck
pnpm test                     # domain, web, Go unit tests, contract tests (needs pnpm db:up)
pnpm build
```

The contract tests build the Go server, create a throwaway database on the dev Postgres, run the server against it and drop it afterwards. `pnpm dev` does not reload the Go server on changes: restart it.

**Dev CLI.** `pnpm forge` drives a running server through the same HTTP API as the app (it never writes to the database), for you and for coding assistants:

```bash
pnpm forge demo                       # new local account with a program, signed in
pnpm forge week                       # this week's workouts with their ids
pnpm forge session start <scheduledId>
pnpm forge session show <sessionId>
pnpm forge session discard <sessionId>
pnpm forge api GET /api/progress/weekly --json
pnpm forge --help
```

Run it with pnpm from `pwa/` or `pwa/apps/cli`. From anywhere else, run the file with Node instead (the repository root has no pnpm version pinned): `node pwa/apps/cli/src/main.ts …`, or add `alias forge="node /path/to/forge/pwa/apps/cli/src/main.ts"` to your shell. Sessions are saved per profile (`--profile` or `FORGE_PROFILE`) in `pwa/.forge-cli/`, which is gitignored, and are only sent back to the server they came from. `demo` refuses non-local servers. Add `--json` for machine-readable output; errors exit 1 (API) or 2 (usage).

**Seeds.** The exercise library, mobility library and built-in programs are written in TypeScript (`packages/domain/src/seeds`). After changing them run `pnpm seeds:export`, which writes the JSON the Go server embeds (`apps/server/domain/data`). A contract test fails if they are out of sync.

**Schema changes.** Add `apps/server/store/migrations/NNNN_name.sql` (statements separated by `--> statement-breakpoint`) and an entry in `migrations/meta/_journal.json` with a larger `when`. Migrations run when the server starts and are recorded in `drizzle.__drizzle_migrations`, the table the earlier Node server used, so existing databases keep working.

## Deploying to Hostinger VPS with Coolify

A single image (`Dockerfile`) serves the PWA and the API on the same domain, so cookies work without CORS. **Step-by-step guide (Spanish), including backups and the pre-deploy check: [DEPLOY.md](DEPLOY.md).**

1. In Coolify: **New resource → Docker Compose**, pointing at the repo, with `pwa/` as the base directory and `docker-compose.yml` as the compose file.
2. Variables:
   - `POSTGRES_PASSWORD`: a long random password (required).
   - `COOKIE_SECURE=true`: Coolify serves over HTTPS.
   - `ALLOW_REGISTRATION=true` to create your account; change it to `false` afterwards to close sign-ups.
   - `VAPID_SUBJECT=mailto:you@example.com` to turn on rest alerts with the phone locked (see below).
   - `GROQ_API_KEY` (optional) to enable AI analysis (see AI analysis below).
   - `PUBLIC_URL`, `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASSWORD`, `SMTP_FROM` to send verification and password-reset emails (see Email below).
3. Assign your domain to the `app` service as `https://your-domain:3000` (3000 is the container port; the app is not published on a host port, only through Coolify's proxy). Postgres has no public port and its data lives in the `forge-db` volume. Turn on backups (see Backups below).
4. On your phone, open the domain and choose **Install app / Add to home screen**.

Server environment variables: `DATABASE_URL`, `PORT` (3000), `HOST`, `COOKIE_SECURE` (defaults to true when `APP_ENV=production`, as in the image), `ALLOW_REGISTRATION`, `WEB_DIR`, `RATE_LIMIT` (true; limits sign-in and sign-up to 10 per minute per IP), `TRUST_PROXY` (true in docker-compose.yml: behind Coolify's Traefik the client IP is the last `X-Forwarded-For` entry; false by default, when the header is ignored), `VAPID_SUBJECT` (`mailto:` or `https:` contact; enables Web Push), `VAPID_PRIVATE_KEY` (optional, base64url of the raw 32-byte P-256 scalar; by default the server generates a key on first start and keeps it in the database), `PUSH_ALLOW_INSECURE_ENDPOINTS` (test-only: accepts `http://` push endpoints; never set it in production), `GROQ_API_KEY`, `GROQ_MODEL`, `GROQ_BASE_URL`, `AI_DAILY_LIMIT` (AI analysis, see below).

### Rest alerts with the phone locked

With `VAPID_SUBJECT` set, the server sends a Web Push when a rest ends, so the alert arrives even with the phone locked and the app closed. No key setup is needed: the VAPID key pair is created on first start and stored in the database, so it survives restarts. Do not delete the `server_keys` row (or change `VAPID_PRIVATE_KEY`) afterwards: devices would have to enable alerts again. Without `VAPID_SUBJECT`, push is off and the app falls back to in-page alerts. On iPhone, the app must be installed to the home screen. Delivery goes through the browser vendor's push service, so the server needs outbound HTTPS.

### Email

Set `SMTP_HOST` (plus `SMTP_PORT`, `SMTP_USER`, `SMTP_PASSWORD`, `SMTP_FROM` such as `FORGE <no-reply@your-domain>`) and `PUBLIC_URL` (for example `https://forge.example.com`, used in the links; the server refuses to start without it). Port 587 uses STARTTLS (default), port 465 implicit TLS. Any SMTP relay works (Resend, Brevo, Mailgun, your own). Email enables verification links (48 h) and "forgot password" (1 h links); without it the web app hides "forgot password". For development, `MAIL_LOG=true` writes each email, link included, to the server log instead of sending it. `SMTP_TLS=none` (plain SMTP) exists only for the contract tests.

### AI analysis (Groq)

Optional. With `GROQ_API_KEY` set, the app offers an AI summary of each finished strength session, a weekly report and an AI-built program draft. Variables:

| Variable | Default | Notes |
|---|---|---|
| `GROQ_API_KEY` | empty | Empty = the feature is off (`503 ai_disabled`, the web app hides it). Never logged. |
| `GROQ_MODEL` | `openai/gpt-oss-120b` | Models without `json_schema` support fall back to `json_object` automatically. |
| `GROQ_BASE_URL` | `https://api.groq.com/openai/v1` | OpenAI-compatible base URL. |
| `AI_DAILY_LIMIT` | `20` | Generations per user in a rolling 24 h, all kinds together (`429 ai_quota` after that). Failed generations do not use it up, but the same number of failures in 24 h also blocks. |

AI programs are checked by the server before they are saved (`apps/server/api/ai_quality.go`): weekly sets per muscle, frequency, push/pull balance, progression, deloads, leg days and session length. The model gets up to three attempts to correct what is found.

Generating happens only on request. It sends the athlete's profile (age, height, experience, goals, injury notes, preferred unit) and the training data of the session or week to Groq, never the email address or user id, and only after the user consents in the app (`POST /api/ai/consent`); consent can be withdrawn at any time. The server logs model, latency, token usage and status of each call, never the prompts or answers. Analyses are stored in `ai_analyses` (included in the account export, deleted with the account). The API is described in `packages/domain/src/api.ts`.

### Connecting other AI assistants (MCP)

`/mcp` is an [MCP](https://modelcontextprotocol.io) server (Streamable HTTP, stateless) so assistants such as Claude, ChatGPT, Gemini or Muse can read the athlete's training data and propose programs (`apps/server/api/mcp.go`). Tools: profile, current program and schedule, programs, workout plan, training history, weekly and per-exercise progress, recovery check-ins, body weight, exercise library and built-in programs (read only), and `create_program_draft`, which saves a draft the athlete reviews at `/programs/:id/preview` and starts from the app. Read tools call the JSON API as the token's user, so they follow the same rules.

Access is per user and revocable in **Profile → Connect other AI assistants** (`/profile/connections`):

- **OAuth 2.1** (`apps/server/api/oauth.go`) for Claude, ChatGPT, Gemini CLI or Claude Code: protected resource metadata, server metadata, dynamic client registration, authorization code with PKCE S256, consent at `/oauth/authorize` in the app, rotating refresh tokens (60 days) and revocation. Scopes: `forge.read` and `forge.drafts`.
- **Personal keys** for clients that only take a header (`Authorization: Bearer forge_pat_…`), at most 10 per user, shown once.

Tokens are stored as SHA-256 hashes; MCP requests are limited to 120 per minute per user. Set `PUBLIC_URL` (for example `https://forgetr.site`) so metadata and preview links use the public origin; without it they come from the request.

### Logs and health

The server logs one JSON line per request (method, route, status, `duration_ms`, bytes, `request_id`, `user_id`) plus errors with stack traces, to stdout, which Coolify shows under Logs. `LOG_LEVEL` is `debug|info|warn|error` (default `info`; health checks and static files log at debug). Every response has `X-Request-Id` (an incoming one is reused). Browser errors are reported to `POST /api/client-errors` and logged at warn level. `GET /api/health` pings the database and answers 503 when it is down; use it as the Coolify health check.

### Forgotten password (no email)

```bash
docker exec -i <app-container> /app/forge-server reset-password you@example.com
```

It reads the new password (at least 10 characters) from stdin and closes every session of that account. `forge-server help` lists the commands.

### Backups

- **Coolify:** add a **Scheduled Task** on the `postgres` container that runs `pg_dump` into the `forge-backups` volume (exact command in [DEPLOY.md](DEPLOY.md)), and copy the dumps off the server. Test a restore once.
- **Script:** `scripts/backup.sh` runs `pg_dump -Fc` against `DATABASE_URL`, writes `forge-<UTC timestamp>.dump` into a directory (default `./backups`) and deletes dumps older than N days (default 14): `DATABASE_URL=… scripts/backup.sh /var/backups/forge 30`. Run it from a VPS cron job or a Coolify scheduled task, and copy the files off the server.
- **Restore:** `pg_restore --clean --if-exists --no-owner -d "$DATABASE_URL" forge-20261215-030000.dump` (into an empty database, or on top of the existing one with `--clean`). Stop the app first.
- **Per user:** Profile has "Export my data" (JSON, importable into an empty account, plus a CSV of sets). It is a user-level backup, not a replacement for database backups.

## Progress, recovery and in-session tools

- **Progress** (`/progress`): weekly volume and plan adherence, per-exercise charts (e1RM with Epley for 1–12 reps, top weight, volume) and personal records, the history of finished sessions with their detail, and body weight. Loads are shown in the athlete's unit; records are computed from the recorded sets.
- **Recovery** (`/recovery`): a daily check-in (sleep, energy, fatigue, soreness, stress, joint discomfort). The server rates it normal / caution / priority recovery with fixed rules (see `RecoveryReason` in `packages/domain/src/api.ts`). It is a training guide, not medical advice. Inicio shows today's status.
- **Redo my plan** (`/profile/redo`): the onboarding questions again with the current profile, then another program, an AI one or the same. The previous program is paused and history is kept. Saving new goals or gym days in the profile offers it, since the active program does not follow them.
- **How to do it**: each exercise in the session plan and the live session opens its instructions (cached for offline use) and a YouTube search with example videos.
- **Live session**: a load suggestion from the previous session (never applied automatically; `packages/domain/src/progression.ts`), optional RIR per set, notes per set and per session, and swapping an exercise for a seeded alternative or any library exercise until one of its sets is logged. All of these work offline through the queue.

## How it works offline

- The app shell is precached by the service worker, so the app opens without a connection.
- Queries are persisted in `localStorage` for 7 days, so you can see your plan and calendar at the gym without signal.
- Every change goes into a durable queue (`forge.queue.v1`). This covers starting strength or cardio, sets, undo, rest, pause, finishing and discarding, logging mobility or soccer, and moving, skipping or restoring calendar days. The change is applied to the screen first and then sent in order. Each change has an id (idempotent on the server) and the instant you made it, so durations and rest times keep their real values even if they sync later.
- If the server rejects a change for good, it is dropped and a notice is shown. Network errors are retried every 15 s, and as soon as the connection or the tab comes back.

## Known limitations

- **Changing programs** (use a template, activate, restart, pause) needs a connection. Training and the calendar work offline.
- If a strength session started offline was already open on another device, the server keeps that one and the offline changes to the new one are dropped (with a notice).
- **End-of-rest alerts in the background** are best-effort. With `VAPID_SUBJECT` set they arrive by Web Push; without it, they use local notifications while the browser keeps the page alive. With the app on screen, vibration and sound work, and the screen stays on (Wake Lock).
- The Android app's measurement photos and local backup are not part of the web version.
