# Sunbula admin dashboard

The platform admin's web dashboard (Plan 3, `docs/superpowers/specs/2026-11-12-sunbula-admin-design.md`):
mosques and their managers' invite codes, transfer codes for deactivated mosques, new codes for
people who forgot their password, and the platform's admins. React 19, TypeScript, Vite, React
Router, TanStack Query; Arabic only, right to left. The approved screens are indexed in
[`docs/screens.md`](docs/screens.md).

## Run it

```bash
pnpm install                                        # once, at the repo root
docker compose --profile app up -d --wait api       # the API on 127.0.0.1:3000
pnpm --filter admin dev                             # http://localhost:5173
```

The dev server forwards `/api` to `http://localhost:3000`, so the dashboard and the API share one
origin, as they do in production. To sign in locally you need an admin: create a throwaway one
with the API's CLI (`pnpm --filter api cli:create-admin --phone … --password … --name …`, or
inside the container as `tool/run_e2e.sh` does). Never use the real owner's number or password
locally; the production owner admin is created by the owner alone.

## Structure

```
src/
  app/        providers and routes
  core/       shared code: api client, session, design system, formats, strings (i18n/ar.ts)
  features/   auth, mosques, accounts, admins: pages, sheets and each feature's api.ts
```

- Responses are parsed with the `contracts` package's zod schemas (read from source), so an API
  change that breaks the dashboard fails its typecheck or its tests.
- Only `core/` and each feature's `api.ts` may call the API client; features never import each
  other; `core/` never imports a feature. `pnpm lint:arch` (dependency-cruiser) enforces all three.
- Every colour lives in `core/design/tokens.css`, copied from the phone app's tokens.

## Session

The access token is kept in memory and the refresh token in the tab's `sessionStorage`: a reload
keeps you signed in, closing the tab signs you out. Thirty minutes without a click, a key press
or a request sign you out and revoke the refresh token (`POST /auth/logout`). After sign-in the
dashboard checks `GET /me` for the platform admin role and signs anyone else out with a message.

## Tests

```bash
pnpm --filter admin test        # unit and component tests (Vitest, Testing Library, msw)
pnpm --filter admin typecheck
pnpm --filter admin lint
pnpm lint:arch                  # at the repo root
```

The end-to-end run (local only, like the phone app's journey) drives the installed Google Chrome
against the Docker API: sign-in, adding a mosque (60-character name) and its code, deactivating it,
a transfer code, a forgotten-password code, a new admin and their first sign-in, with screenshots
at 1280×800 and 390×844 (in `test-results/`) and a check that no page scrolls sideways.

```bash
apps/admin/tool/run_e2e.sh
```

It builds and starts the stack and creates or resets a throwaway owner admin
(`E2E_ADMIN_PHONE`, `E2E_ADMIN_PASSWORD`; local defaults in the script).

## Production

`pnpm --filter admin build` writes a static site to `dist/`. Serve it behind the same reverse
proxy as the API (the proxy sends `/api/*` to the API, everything else to `dist/`, with
`index.html` for unknown paths), over HTTPS. The proxy must send this Content-Security-Policy:

```
default-src 'self'; img-src 'self' data:; font-src 'self'; style-src 'self'; connect-src 'self'; frame-ancestors 'none'
```

Both fonts are bundled, so nothing is loaded from another origin. The hosting itself (domain,
certificates, the proxy's configuration) is in the production guide, which is separate work.

## Production

Caddy serves the static build and sends `/api/*` to the API on the same origin, with the
Content-Security-Policy set in `deploy/caddy/Caddyfile`. See [`docs/deploy.md`](../../docs/deploy.md).
