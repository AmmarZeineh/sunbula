# Sunbula API

NestJS + Prisma (PostgreSQL) backend for Quran memorization circles. Every route is served under
`/api/v1`; the contract is [`openapi.json`](./openapi.json), generated from the controllers and the
zod schemas in `packages/contracts`.

## Requirements

- Node.js 26 and pnpm 9.15.9, the version in the root `packageManager` field. Node 26 ships no
  corepack, so install it with `npm install -g pnpm@9.15.9`.
- PostgreSQL 16 (`docker compose up -d postgres` at the repository root starts one)
- Docker, for the end-to-end tests (they start their own Postgres with Testcontainers)

## Environment variables

The API validates its configuration at startup (`src/shared/infrastructure/config.ts`) and refuses
to start when a required variable is missing or invalid.

| Variable                        | Required | Default | Meaning                                                                                                                                         |
| ------------------------------- | -------- | ------- | ----------------------------------------------------------------------------------------------------------------------------------------------- |
| `DATABASE_URL`                  | yes      | —       | PostgreSQL connection string, e.g. `postgresql://sunbula:sunbula@localhost:5432/sunbula`. Read by Prisma (migrations and the running app).      |
| `JWT_SECRET`                    | yes      | —       | Secret that signs access tokens; at least 32 characters.                                                                                        |
| `INVITE_PEPPER`                 | yes      | —       | Secret mixed into invite and transfer code hashes; at least 16 characters. Changing it invalidates every open invite and transfer code.         |
| `AUTH_THROTTLE_LIMIT`           | no       | `10`    | Requests per minute per client IP across `POST /auth/login` and `/auth/redeem` (see [Rate limits](#rate-limits-and-proxies)).                   |
| `AUTH_PHONE_THROTTLE_LIMIT`     | no       | `5`     | Requests per minute per phone number across `POST /auth/login` and `/auth/redeem`, and per account for `POST /me/password`.                     |
| `TRUST_PROXY`                   | no       | `false` | `false`, `true` or the number of proxy hops in front of the API, passed to Express `trust proxy` (see [Rate limits](#rate-limits-and-proxies)). |
| `DB_TX_TIMEOUT_MS`              | no       | `15000` | How long one database transaction may run before it is rolled back; the request then answers 503 `TRY_AGAIN`.                                   |
| `DB_TX_MAX_WAIT_MS`             | no       | `5000`  | How long a transaction may wait for a database connection; exceeded, the request answers 503 `TRY_AGAIN`.                                       |
| `FIREBASE_SERVICE_ACCOUNT_JSON` | no       | unset   | Firebase service account key (the JSON itself) for push notifications. Unset or empty: pushes are only logged, never sent.                      |
| `OUTBOX_DISPATCH_ENABLED`       | no       | `true`  | `true` or `false`. Whether this instance dispatches the notification outbox every 10 seconds. The tests set `false`.                            |
| `OUTBOX_DISPATCH_SECRET`        | no       | unset   | At least 32 characters. Enables `POST /internal/outbox/dispatch` for an outside scheduler (serverless hosting); unset: that route is a 404.     |
| `PORT`                          | no       | `3000`  | HTTP port.                                                                                                                                      |
| `NODE_ENV`                      | no       | unset   | `production` marks a production deployment.                                                                                                     |

## Rate limits and proxies

- `POST /auth/login` and `POST /auth/redeem` guess a secret, so each request counts against two
  one-minute budgets: one per client IP (`AUTH_THROTTLE_LIMIT`) and one per phone number
  (`AUTH_PHONE_THROTTLE_LIMIT`; every format of a number shares it). Over either: 429
  `TOO_MANY_REQUESTS`.
- `POST /auth/refresh` and `POST /auth/logout` are not throttled: a refresh token is a 256-bit
  random value that cannot be guessed, and the apps refresh every 15 minutes, so a shared address
  (a reverse proxy, carrier NAT) must never starve them.
- `POST /me/password` is throttled per signed-in account (`AUTH_PHONE_THROTTLE_LIMIT`), and
  transfer code redeems per account (`AUTH_THROTTLE_LIMIT`).
- The client IP is the socket address unless `TRUST_PROXY` says how many proxies sit in front of
  the API. Behind a reverse proxy or PaaS router, set it to the number of hops (usually `1`): the
  client IP is then read from `X-Forwarded-For`, so each client gets its own budget. `true`
  trusts every hop, i.e. the left-most address, which a client can forge unless the outermost
  proxy overwrites the header; prefer a number. Without a proxy keep `false`, otherwise any client
  could pick a fresh budget by sending its own `X-Forwarded-For`.
- The per-phone budget is shared by everyone who types that number, so repeated wrong attempts
  by someone else can make its owner wait out the minute. This is accepted: it only delays the
  owner by a minute and bounds guessing of their password.
- The counters live in Postgres (table `RateLimitBucket`, one fixed one-minute window per
  client), so every API instance and every serverless invocation shares one budget per client.
  Rows whose window and block have ended are deleted as new attempts arrive.

## Running locally

```sh
pnpm install                                   # also generates the Prisma client
docker compose up -d postgres                  # from the repository root
export DATABASE_URL=postgresql://sunbula:sunbula@localhost:5432/sunbula
export JWT_SECRET=change-me-to-a-secret-of-32-characters-or-more
export INVITE_PEPPER=change-me-16-chars
pnpm --filter api exec prisma migrate deploy   # apply the migrations
pnpm --filter api build
pnpm --filter api start                        # http://localhost:3000/api/v1/health
```

### Creating the platform admin

The first account is created from the command line; everyone else gets in through an invite.

```sh
pnpm --filter api cli:create-admin --phone 0944123456 --password '<password>' --name 'Name'
```

It creates the account for `--phone` (or promotes the existing one) to platform admin and sets
`--password`. `--name` names the account only when it has no name yet. It prints the account id.
It needs the same environment as the API.

## Deploy

The API ships as one Docker image built from the repository root:

```sh
docker build -f deploy/api/Dockerfile -t sunbula-api .
```

It holds the compiled API, production dependencies, the Prisma client and CLI, `prisma/`
(schema and migrations) and the Mushaf dataset. It runs as the unprivileged `node` user with
`NODE_ENV=production` and listens on port 3000. No secret or `.env` file is baked in: every
setting comes from the environment at run time (see [Environment variables](#environment-variables)).

**Rollout.** Apply the migrations with the new image before starting it, as a one-off task:

```sh
docker run --rm -e DATABASE_URL=... sunbula-api node_modules/.bin/prisma migrate deploy
```

Start the new API only once that exits 0. Migrations are forward-only; take a backup first.

**Secrets.** `DATABASE_URL`, `JWT_SECRET` and `INVITE_PEPPER` are required and secret.
`FIREBASE_SERVICE_ACCOUNT_JSON` (secret) enables push
notifications. Keep them in the platform's secret store, never in the image or the repository.

**Instances.** Any number of API instances may run: rate-limit counters are in Postgres and
outbox claims keep dispatchers off each other's events.

**Serverless.** `src/serverless.ts` exports the API as one request handler (Vercel:
`vercel.json`, `api/index.js`). Nothing runs between requests there, so set
`OUTBOX_DISPATCH_ENABLED=false` and `OUTBOX_DISPATCH_SECRET`, and have a scheduler call
`POST /api/v1/internal/outbox/dispatch` with `Authorization: Bearer <secret>` (each call delivers
one batch; 204). Without the secret that route does not exist (404). See
[`docs/deploy-vercel.md`](../../docs/deploy-vercel.md).

**Behind a proxy.** Set `TRUST_PROXY` to the number of proxy hops (usually `1`) so each client is
throttled by its own address.

**Health.** `GET /api/v1/health` answers 200 `{"status":"ok"}` without authentication; the image's
`HEALTHCHECK` polls it.

**Backups.** All state is in PostgreSQL. Schedule regular `pg_dump` backups (or the provider's
point-in-time recovery), keep them off the database host, and test a restore.

**Admin CLI.** In a running deployment: `node dist/src/cli/create-admin.js --phone ... --password
... --name ...` inside the container (same environment as the API). It creates the **owner admin**,
the platform admin nobody can remove; running it again for the same phone resets its password (the
dashboard cannot). Other admins are added from the dashboard.

### Continuous integration

`.github/workflows/ci.yml` runs on pushes to `main` and on pull requests. A `changes` job decides
whether the `api` job (install, typecheck, lint, lint:arch, prettier, unit and e2e tests, OpenAPI
drift check, Docker build) needs to run. Branch protection should require only the `ci-ok` check:
it passes when `api` succeeded or was skipped because nothing it covers changed, and fails when
`changes` or `api` failed or was cancelled. (A skipped job counts as passed, so requiring `api`
itself would let a pull request through when `changes` failed.)

### The stack locally

`docker compose --profile app up --build` (from the repository root) starts Postgres, runs
`migrate` (`prisma migrate deploy`, then exits) and then `api` on http://localhost:3000 (the API
and Postgres ports are bound to `127.0.0.1` only). Compose builds its own `sunbula-api:compose`
tag, separate from a manual `sunbula-api` build. `api`
reads `apps/api/.env.example` for development defaults, then `apps/api/.env` when it exists
(its values win); `DATABASE_URL` always points at the compose Postgres. These defaults are for
the local stack only: production sets real secrets through the host's environment or secret
store, never the `.env.example` values. `docker compose --profile app down` stops it and keeps
the database volume. `docker compose up -d postgres` alone still starts only the database.

- The compose project is named `sunbula-platform`, so the database volume is now
  `sunbula-platform_pgdata` (it was `sunbula_pgdata`); data in an older volume is not
  carried over.
- When `FIREBASE_SERVICE_ACCOUNT_JSON` is set, the local stack sends real push notifications for
  the outbox rows in its database. Set `OUTBOX_DISPATCH_ENABLED=false` in `apps/api/.env` to stop
  it.

## Scripts

Run from the repository root with `pnpm --filter api <script>`:

| Script             | What it does                                                                                 |
| ------------------ | -------------------------------------------------------------------------------------------- |
| `build`            | Builds `packages/contracts`, then compiles the API to `dist/`.                               |
| `start`            | Runs the compiled API (`dist/src/main.js`).                                                  |
| `cli:create-admin` | Builds, then creates or resets the owner admin (see above).                                  |
| `openapi`          | Builds, then writes `openapi.json`. Needs no database or environment variables.              |
| `test`             | Unit tests (`src/**/*.spec.ts`).                                                             |
| `test:e2e`         | End-to-end tests (`test/e2e/*.e2e-spec.ts`) against a Testcontainers Postgres. Needs Docker. |
| `typecheck`        | `tsc --noEmit`.                                                                              |
| `prisma:generate`  | Regenerates the Prisma client (also runs on install).                                        |

The repository root runs the whole gate across all packages:

```sh
pnpm typecheck && pnpm lint && pnpm lint:arch && pnpm test && pnpm test:e2e
```

`pnpm lint:arch` checks the Clean Architecture rules (no `domain/` file imports Nest, Prisma or
infrastructure code).

## Tests

- **Unit tests** need nothing but Node: `pnpm --filter api test`.
- **End-to-end tests** need a running Docker daemon: `pnpm --filter api test:e2e`. One Postgres
  container starts per run; every test file gets its own freshly migrated database and boots the
  real app. The test environment (secrets, `OUTBOX_DISPATCH_ENABLED=false`) comes from
  `test/support/test-env.ts`, so no variables need to be set.
- `test/e2e/journey.e2e-spec.ts` walks the whole flow over HTTP: admin → mosque and manager →
  circle and teacher → student and guardians → paper history, session, attendance, recitation →
  what the guardian and the manager see.

## OpenAPI document

`openapi.json` is committed: the mobile app's Dart client is generated from it. Regenerate it after
changing a controller or a contract, and commit the result:

```sh
pnpm --filter api openapi
```

The output is deterministic (running it twice changes nothing). Every protected route requires the
`bearer` scheme (an access token from `/auth/login`, `/auth/redeem` or `/auth/refresh`); every
route documents errors as the shared `Error` response, whose body is
`{ "error": { "code": "SCREAMING_SNAKE", "message": "..." } }`.

The document is OpenAPI 3.0. Routes, parameters and security come from the controllers
(`@nestjs/swagger`); every component schema is generated straight from the zod contracts with
zod's OpenAPI 3.0 target (`src/openapi/zod-components.ts`), so a nullable field is
`nullable: true` and a shared schema (e.g. `IssuedInviteDto`) is a `$ref`. Response schemas omit
`additionalProperties: false`, so clients keep working when the server adds a field.

Errors raised outside the use cases have the same body: `ROUTE_NOT_FOUND` (404),
`MALFORMED_REQUEST` (400: the body is not valid JSON or the URL is malformed),
`PAYLOAD_TOO_LARGE` (413), `TRY_AGAIN` (503: the database was too busy, e.g. a transaction timed
out or hit a deadlock; nothing was written, so the request may simply be retried),
`INTERNAL_ERROR` (500; the cause is logged, never sent).

## Behavior notes

- Corrections differ between attendance and recitations. Correcting attendance
  (`PUT /sessions/:id/attendance`) needs the actor's current teaching rights on the circle (an
  active circle, and its current teacher or its mosque's manager), and then the edit window (the
  recorder within 24 hours, the manager any time). Correcting a recitation
  (`PUT /recitations/:id`) lets its original recorder correct it within 24 hours even after they
  stopped teaching the circle or it was archived; the manager of the recitation's mosque any time.
- `POST /circles/:circleId/students` takes an optional `idempotencyKey`: a retry of the same
  request answers 200 with the first student and `replayed: true` (a new student is 201 with
  `replayed: false`). Invite codes are shown only once, so the replay's `invites` entries carry
  only the guardian numbers, never `invite` or `inviteWithheld`; reissue a code per guardian if
  the first response was lost. Keys do not expire, as for recitations; instead a retry is
  answered only to an actor who still gets the student's current view (its guardians, its
  current manager or teacher), so a late retry by the old teacher after a move or transfer is
  403 `NOT_ALLOWED` and does not show where the student is now.
- A deactivated student keeps its last mosque. That mosque's manager brings it back with
  `POST /students/:id/reactivate` (a circle of the same mosque; recorded as a STUDENT revision),
  or releases it to another mosque with a transfer code, whose redeem reactivates it (also
  recorded as a STUDENT revision). Guardians cannot release a deactivated student, and
  deactivating revokes the student's open transfer codes, so a code the family made before can no
  longer be redeemed (409 `TRANSFER_CODE_REVOKED`).
- Mosque-level invite reissues (`POST /students/:id/guardians/:accountId/invite`,
  `POST /circles/:id/teacher/invite`) only serve first logins: for an account that already has a
  password they answer 409 `ACCOUNT_ALREADY_ACTIVE`, whoever asks, because a code lets its holder
  set a new password. A user who lost their password is reset by the platform admin
  (`POST /admin/accounts/:accountId/invite`, after `GET /admin/accounts?phone=`).

## Production

One server with Docker Compose: Caddy (HTTPS, the admin dashboard) in front of the API and
Postgres. The whole procedure, backups included, is in [`docs/deploy.md`](../../docs/deploy.md).
The free setup (Vercel + Supabase: `vercel.json`, `src/serverless.ts`) is in
[`docs/deploy-vercel.md`](../../docs/deploy-vercel.md).
