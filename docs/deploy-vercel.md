# Free deployment: Vercel + Supabase

The free setup with no card: the API runs as a serverless function on Vercel's Hobby plan,
the database is Supabase's free plan, and Supabase's scheduler triggers notification delivery.
When the app outgrows it, move to one server with [`deploy.md`](deploy.md).

```
phone app ─────────────────────────────► sunbula-api.vercel.app ──► Supabase Postgres
browser ──► sunbula-admin.vercel.app ── /api/* ──┘  (one function)        │
              (static dashboard)                     ▲                    │
                                                     └── every 30 s ── pg_cron (in Supabase)
                                                  POST /internal/outbox/dispatch
```

- **API** (`apps/api/vercel.json`): the whole NestJS app is one Vercel Function
  (`apps/api/api/index.js` → `src/serverless.ts`). The first request of an instance starts the
  app (1–2 s), later ones reuse it. Nothing runs between requests, so:
  - push notifications are delivered by `POST /api/v1/internal/outbox/dispatch`, which Supabase's
    `pg_cron` calls every 30 seconds (guardians get them within about half a minute);
  - sign-in rate limits are counted in Postgres (`RateLimitBucket`), shared by every instance.
- **Dashboard** (`apps/admin/vercel.json`): the static build; `/api/*` is forwarded to the API,
  so both share one origin (no CORS), with the strict Content-Security-Policy.
- **Database**: Supabase. The API connects through the **transaction pooler** (suited to many
  short-lived serverless connections); migrations and backups use the **session pooler**.

| Free limit | Plenty for a pilot? |
| --- | --- |
| Vercel Hobby: 1 M function calls and 4 h of CPU a month | The scheduler uses ~87 k calls and a few minutes of CPU; the rest is app traffic. |
| Vercel Hobby: **personal, non-commercial use only** | Fine while Sunbula is free for mosques. Charging for it means Vercel Pro. |
| Supabase: 500 MB database | Yes. |

## 0. Before you start

The `main` branch on GitHub must contain this setup (merge the open pull requests). Vercel
deploys `main` to production on every push.

## 1. Supabase: two connection URLs

In your Supabase project → **Connect** → **Direct (Connection string)**:

1. **Transaction pooler** (port **6543**). Copy it, put your database password in place of
   `[YOUR-PASSWORD]`, and add `?pgbouncer=true&connection_limit=3`:
   ```
   postgresql://postgres.xxxx:PASSWORD@aws-…-eu-west-3.pooler.supabase.com:6543/postgres?pgbouncer=true&connection_limit=3
   ```
   This is **`DATABASE_URL`**.
2. **Session pooler** (port **5432**), with your password, plus `?sslmode=require`. This is
   **`MIGRATION_DATABASE_URL`**, also used for backups and for creating the owner admin.

Both contain the database password: never paste them in chats, screenshots or the repository.

## 2. The API on Vercel

1. Sign up at <https://vercel.com> with GitHub (Hobby plan, no card).
2. **Add New → Project** → import the `sunbula` repository.
3. **Project Name** `sunbula-api`. **Root Directory**: `apps/api` (Edit → pick the folder).
   Framework Preset: **Other**. Leave the build and install settings alone: `apps/api/vercel.json`
   sets them.
4. **Environment Variables**:

   | Name | Value |
   | --- | --- |
   | `DATABASE_URL` | the transaction pooler URL (1.1) |
   | `MIGRATION_DATABASE_URL` | the session pooler URL (1.2). **Production environment only** (untick Preview and Development), so only production builds migrate. |
   | `JWT_SECRET` | random, 64 characters (see below) |
   | `INVITE_PEPPER` | random, 48 characters |
   | `OUTBOX_DISPATCH_SECRET` | random, 64 characters; you also give it to Supabase in step 4 |
   | `OUTBOX_DISPATCH_ENABLED` | `false` |
   | `TRUST_PROXY` | `1` (Vercel replaces X-Forwarded-For with the real client address) |
   | `NODE_ENV` | `production` |
   | `FIREBASE_SERVICE_ACCOUNT_JSON` | the Firebase key's content (or leave out for now) |

   Random values, on your Mac: `openssl rand -hex 32` (64 characters), `openssl rand -hex 24`
   (48). Keep `JWT_SECRET` and `INVITE_PEPPER` in your password manager and never change them:
   changing `JWT_SECRET` signs everyone out, changing `INVITE_PEPPER` breaks open invite codes.
5. **Deploy.** The build compiles the API and applies the database migrations. (The install step
   runs with `NODE_ENV=development` on purpose: `NODE_ENV=production`, which the build also sees,
   would make pnpm skip the TypeScript compiler.)
6. The function runs in Paris (`"regions": ["cdg1"]` in `apps/api/vercel.json`), next to the
   Supabase project (West EU, Paris, `eu-west-3`). If the database ever moves, move the function
   to the nearest Vercel region too: every request makes several database round trips.
7. Note the production address on the project page (`https://sunbula-api.vercel.app` unless the
   name was taken) and open `https://<api address>/api/v1/health` → `{"status":"ok"}`.

## 3. The dashboard on Vercel

1. If the API address is not `https://sunbula-api.vercel.app`, change the `/api/:path*` rewrite
   in `apps/admin/vercel.json` to the real address and push to `main` first.
2. **Add New → Project** → the same repository again. **Project Name** `sunbula-admin`, **Root
   Directory** `apps/admin`, Framework Preset **Vite**. No environment variables. **Deploy**.
3. Open `https://sunbula-admin.vercel.app`: the sign-in page.

All dashboard requests reach the API through Vercel's proxy, so they share one sign-in rate
limit (10 a minute). With a handful of admins that is no problem.

## 4. Notification delivery: the scheduler in Supabase

1. Supabase → **Database → Extensions**: enable **pg_cron** and **pg_net**.
2. Supabase → **SQL Editor** → run, with your API address and your `OUTBOX_DISPATCH_SECRET`:

   ```sql
   -- The secret lives in Supabase Vault, not in the job's text.
   select vault.create_secret('<OUTBOX_DISPATCH_SECRET>', 'outbox_dispatch_secret');

   select cron.schedule(
     'sunbula-outbox-dispatch',
     '30 seconds',
     $$
     select net.http_post(
       url := 'https://<api address>/api/v1/internal/outbox/dispatch',
       headers := jsonb_build_object(
         'Authorization',
         'Bearer ' || (select decrypted_secret from vault.decrypted_secrets
                       where name = 'outbox_dispatch_secret')
       ),
       timeout_milliseconds := 60000
     );
     $$
   );
   ```

3. Check after a minute:

   ```sql
   select status_code, created
   from net._http_response order by created desc limit 5;   -- 204 = delivered a batch
   ```

   `401`: the secret differs from Vercel's. `404`: `OUTBOX_DISPATCH_SECRET` is not set on Vercel
   (or the address is wrong).

To change the secret later: `select vault.update_secret((select id from vault.secrets where name
= 'outbox_dispatch_secret'), '<new secret>');` and the same value on Vercel (then redeploy).
To stop the job: `select cron.unschedule('sunbula-outbox-dispatch');`

## 5. The owner admin

The first platform admin is created from your Mac against the production database. **The owner
does this personally** and chooses the phone number and password. In the repository:

```sh
pnpm install
cd apps/api
 DATABASE_URL='<MIGRATION_DATABASE_URL>' OUTBOX_DISPATCH_ENABLED=false \
   JWT_SECRET=x-unused-here-but-required-32-chars INVITE_PEPPER=x-unused-16-chars \
   pnpm cli:create-admin --phone <phone> --password '<password>' --name '<name>'
```

- The leading space keeps the password out of the shell history.
- `OUTBOX_DISPATCH_ENABLED=false`: the command starts the app for a moment and must not deliver
  (or, without the Firebase key, swallow) notifications that wait for the real API.
- The two secrets only satisfy the config check; this command uses neither.

Then sign in on the dashboard.

## 6. The phone app

```sh
cd apps/mobile
flutter build appbundle --release --dart-define=API_BASE_URL=https://<api address>
```

The address is compiled into the app; changing it needs a new release. The Mushaf font licence
must be settled before any store release (`apps/mobile/README.md`).

## 7. Backups (from your Mac)

Supabase's free plan keeps no backup you can download. At least weekly:

```sh
mkdir -p ~/.sunbula && chmod 700 ~/.sunbula
pbpaste > ~/.sunbula/db-url && chmod 600 ~/.sunbula/db-url   # copy MIGRATION_DATABASE_URL first
deploy/scripts/backup-remote.sh                             # ~/sunbula-backups/sunbula-<time>.dump
```

It needs Docker running. Restore into a fresh database:

```sh
docker run --rm -i postgres:18-alpine pg_restore --no-owner --no-privileges \
  -d '<target URL>' < ~/sunbula-backups/sunbula-<time>.dump
```

`ERROR: schema "public" already exists` at the end is expected and harmless.

## 8. Check once after the first deploy

Ask Claude to check the live API: health, a sign-in through the dashboard, the rate limits
(a faked `X-Forwarded-For` must not buy extra tries), and the scheduler's responses.

## Everyday operations

- **Deploy:** push to `main`. Both projects rebuild; migrations run in the API's production build.
- **Logs:** Vercel → project → **Logs** (filter by status 500 for errors).
- **Rollback:** Vercel → **Deployments** → an earlier one → **Instant Rollback**. It does not
  undo database migrations.
- **Scheduler history:** `select * from cron.job_run_details order by start_time desc limit 10;`
- **Usage:** Vercel → **Usage** (function calls, CPU); Supabase → **Reports** (database size).
