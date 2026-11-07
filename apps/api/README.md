# Sunbula API

NestJS + Prisma (PostgreSQL) backend for Quran memorization circles. Every route is served under
`/api/v1`; the contract is [`openapi.json`](./openapi.json), generated from the controllers and the
zod schemas in `packages/contracts`.

## Requirements

- Node.js 22 and pnpm 9 (`corepack enable`)
- PostgreSQL 16 (`docker compose up -d postgres` at the repository root starts one)
- Docker, for the end-to-end tests (they start their own Postgres with Testcontainers)

## Environment variables

The API validates its configuration at startup (`src/shared/infrastructure/config.ts`) and refuses
to start when a required variable is missing or invalid.

| Variable                        | Required | Default | Meaning                                                                                                                                    |
| ------------------------------- | -------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| `DATABASE_URL`                  | yes      | —       | PostgreSQL connection string, e.g. `postgresql://sunbula:sunbula@localhost:5432/sunbula`. Read by Prisma (migrations and the running app). |
| `JWT_SECRET`                    | yes      | —       | Secret that signs access tokens; at least 32 characters.                                                                                   |
| `INVITE_PEPPER`                 | yes      | —       | Secret mixed into invite and transfer code hashes; at least 16 characters. Changing it invalidates every open invite and transfer code.    |
| `APP_DOWNLOAD_URL`              | yes      | —       | URL of the app download page, placed in the WhatsApp invite message.                                                                       |
| `AUTH_THROTTLE_LIMIT`           | no       | `10`    | Requests per minute per IP across all `/auth/*` routes.                                                                                    |
| `FIREBASE_SERVICE_ACCOUNT_JSON` | no       | unset   | Firebase service account key (the JSON itself) for push notifications. Unset or empty: pushes are only logged, never sent.                 |
| `OUTBOX_DISPATCH_ENABLED`       | no       | `true`  | `true` or `false`. Whether this instance dispatches the notification outbox every 10 seconds. The tests set `false`.                       |
| `PORT`                          | no       | `3000`  | HTTP port.                                                                                                                                 |
| `NODE_ENV`                      | no       | unset   | `production` marks a production deployment.                                                                                                |

## Running locally

```sh
pnpm install                                   # also generates the Prisma client
docker compose up -d postgres                  # from the repository root
export DATABASE_URL=postgresql://sunbula:sunbula@localhost:5432/sunbula
export JWT_SECRET=change-me-to-a-secret-of-32-characters-or-more
export INVITE_PEPPER=change-me-16-chars
export APP_DOWNLOAD_URL=https://example.com/app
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

## Scripts

Run from the repository root with `pnpm --filter api <script>`:

| Script             | What it does                                                                                 |
| ------------------ | -------------------------------------------------------------------------------------------- |
| `build`            | Builds `packages/contracts`, then compiles the API to `dist/`.                               |
| `start`            | Runs the compiled API (`dist/src/main.js`).                                                  |
| `cli:create-admin` | Builds, then creates or promotes the platform admin (see above).                             |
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
`PAYLOAD_TOO_LARGE` (413), `INTERNAL_ERROR` (500; the cause is logged, never sent).
