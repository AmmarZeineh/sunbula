# Sunbula Admin Dashboard Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A web dashboard in Arabic for the platform admin: add mosques and invite their managers, manage mosques, issue transfer codes for deactivated mosques, reset anyone's access, and manage admins under a permanent owner admin. It comes with the API changes it needs.

**Architecture:**
- **Backend first** (Tasks 1–3), in the existing NestJS Clean Architecture: the invite message loses its download link, mosques report whether their manager has joined, and admins become manageable with a protected owner admin.
- **Dashboard** (Tasks 4–8): `apps/admin`, a Vite + React + TypeScript single-page app in the pnpm workspace. Feature folders (`auth`, `mosques`, `accounts`, `admins`) over a small `core` (API client, session, design). Pages never call `fetch`; they use each feature's `api.ts`, which uses `core/api/client.ts` and parses responses with the `contracts` zod schemas.

**Tech Stack:**
- Backend: NestJS 11, Prisma 6, PostgreSQL 16, zod 4 (existing).
- Dashboard:
  - React 19, react-dom, react-router 7 (library mode), TypeScript 5, Vite 7;
  - @tanstack/react-query 5 for server state;
  - CSS modules, no component library;
  - Vitest 3, @testing-library/react, @testing-library/user-event, msw 2 (API mocks), jsdom;
  - Playwright for the local end-to-end run.
- Shared: the workspace package `contracts` (zod schemas and types).

**Spec:** `docs/superpowers/specs/2026-11-12-sunbula-admin-design.md` (approved by the owner on 2026-11-12). The platform spec `2026-11-04-sunbula-design.md` §11 is its origin. Both travel with this plan.

## Global Constraints

- **Copy:** Arabic only, right to left (`<html lang="ar" dir="rtl">`). Every string lives in `apps/admin/src/core/i18n/ar.ts`. Strings shown in the approved mockups are approved; any other string carries the comment `// Provisional: not in a mockup.` until the owner approves it.
- **Look:** style A from the spec §6: night-green arched header with the faint dot pattern, Reem Kufi titles, Readex Pro text, ivory page, white cards (radius 18, border `rule`), night buttons with gold-pale text, centred sheets for forms and codes. Colours are copied once from `apps/mobile/lib/core/design/tokens.dart` into `apps/admin/src/core/design/tokens.css`. No other colour literals outside that file (Task 4 adds a lint check).
- **Fonts:** bundled from `apps/mobile/assets/fonts` (ReadexPro-Variable.ttf, ReemKufi-Variable.ttf, OFL.txt). No Google Fonts and no third-party script at runtime.
- **Status pills:** مفعّل (leaf/emerald), بانتظار المدير (gold), موقوف (rose).
- **Codes:** shown once, with "إرسال عبر واتساب" (opens the API's `whatsappUrl` in a new tab, `rel="noopener noreferrer"`) and "نسخ الرسالة" (copies the API's `message`); transfer codes have copy only ("نسخ الرمز"). The expiry from `expiresAt` is shown as a date in Damascus time.
- **Confirmations:** every action that changes data, except adding, opens a confirm sheet first.
- **Session:** access token in memory; refresh token in `sessionStorage` key `sunbula.admin.refresh`; sign out after 30 minutes without activity (pointer, key or request); sign-out calls `POST /auth/logout`.
- **Same origin:** the dashboard calls `/api/v1/...` relative URLs. Vite's dev server proxies `/api` to `http://localhost:3000`. The API gets no CORS.
- **Owner admin:** created only by `cli:create-admin`. The builder never creates the production owner admin and stops to tell the owner when that step is reached (spec §10).
- **Gates:**
  - Backend: `pnpm lint && pnpm lint:arch && pnpm typecheck && pnpm test && pnpm test:e2e`, then `pnpm --filter api openapi` with no diff afterwards.
  - Mobile, when the API changes: `apps/mobile/tool/generate_api.sh`, then `dart format`, `flutter analyze --no-pub --fatal-infos`, `flutter test --no-pub --exclude-tags golden`.
  - Dashboard: `pnpm --filter admin lint && pnpm --filter admin typecheck && pnpm --filter admin test && pnpm --filter admin build`.
- **Branches:** one branch per task group, a PR to `main`, CI green before merge.

## Review Focus

1. **A token expiring mid-action** (left the tab open 20 minutes, then pressed deactivate): the client refreshes once and retries; a failed refresh signs out with a message, never a raw error. Test in Task 4 (`client.test.ts`).
2. **Two clicks on a button that issues a code** (each click revokes the previous code): the button is disabled while the request runs, so only one code is issued and the one shown works. Tests in Tasks 6 and 8.
3. **A phone number typed the local way** (`0944 555 777`, spaces, Arabic digits `٠٩٤٤٥٥٥٧٧٧`): it is normalized before sending, and the API's `INVALID_PHONE` shows under the field. Test in Task 5 (`phone.test.ts`).
4. **A long mosque or person name** (60+ Arabic characters): cards and the code sheet wrap without overflow at 1280 px and at 390 px. Covered by the Playwright run in Task 8 (screenshots at both widths).
5. **Closing the code sheet by accident** (Escape or the backdrop): the sheet asks "أغلقت الرمز؟ لن يظهر مرة أخرى" before closing once a code is shown. Test in Task 6.

---

## File Structure

```
apps/api/
  prisma/migrations/20261112xxxxxx_owner_admin/            Task 3
  src/modules/identity/application/issue-invite.service.ts  Task 1 (message), Task 3 (admin audience)
  src/modules/identity/application/admins/*.use-case.ts     Task 3
  src/modules/identity/presentation/admin-admins.controller.ts Task 3
  src/modules/mosques/presentation/mosque.presenter.ts      Task 2
packages/contracts/src/{common,mosques,accounts,admins}.ts  Tasks 1–3
apps/admin/
  index.html  vite.config.ts  tsconfig.json  package.json  eslint.config.mjs  playwright.config.ts
  public/fonts/                                           Task 4
  src/main.tsx  src/app/{App,router}.tsx                  Task 4
  src/core/design/{tokens.css,ArchedHeader,Sheet,Button,Field,Pill,Card,Snackbar,Shimmer,Veil}.tsx  Task 4
  src/core/i18n/ar.ts                                     Tasks 4–8
  src/core/api/{client,errors}.ts                         Task 4
  src/core/session/{session,idle}.ts                      Task 5
  src/core/format/{phone,dates}.ts                        Task 5
  src/features/auth/{SignInPage,RedeemPage,api,RequireAdmin}.tsx   Task 5
  src/features/mosques/{MosquesPage,AddMosqueSheet,CodeSheet,MosquePage,ConfirmSheet,api}.tsx  Task 6
  src/features/mosques/{DeactivatedStudents,TransferCodeSheet}.tsx Task 7
  src/features/accounts/{AccountsPage,api}.tsx            Task 7
  src/features/admins/{AdminsPage,AddAdminSheet,api}.tsx  Task 8
  e2e/dashboard.spec.ts                                   Task 8
.github/workflows/ci.yml                                  Task 4 (admin job)
.dependency-cruiser.cjs                                   Task 4 (admin layering rule)
```

---

### Task 1: Backend: invite message without a download link

**Files:**
- Modify: `apps/api/src/modules/identity/application/issue-invite.service.ts`, `identity-settings.port.ts`, `identity.module.ts`, `src/shared/infrastructure/config.ts`, `.env.example`, `README.md`, `test/support/test-env.ts`, and the specs and e2e files that set or assert `APP_DOWNLOAD_URL` (`grep -rl APP_DOWNLOAD_URL\|appDownloadUrl apps/api`).
- Test: `issue-invite.service.spec.ts`, `config.spec.ts`, `test/e2e/auth.e2e-spec.ts`.

**Interfaces:**
- Produces: `inviteMessage(code: string, audience: InviteAudience = 'APP'): string` and `type InviteAudience = 'APP' | 'ADMIN'` exported from `issue-invite.service.ts`; `IssueInviteService.issue(accountId: string, issuedBy: string, audience?: InviteAudience)`. Task 3 passes `'ADMIN'`.

- [ ] **Step 1: Change the spec's exact message** in `issue-invite.service.spec.ts`:

```ts
expect(issued.message).toBe(
  'السلام عليكم، تمت دعوتك إلى تطبيق سنبلة لمتابعة حلقات تحفيظ القرآن الكريم.\n' +
    `رمز الدعوة: ${issued.code}\n` +
    'افتح تطبيق سنبلة وأدخل رقم هاتفك ورمز الدعوة.',
);
```

and add `it('admin invites point to the dashboard')`: `inviteMessage('ABC', 'ADMIN')` ends with `'\nافتح لوحة إدارة سنبلة وأدخل رقم هاتفك ورمز الدعوة.'` (provisional copy) and has the same first two lines. In `config.spec.ts`, a config without `APP_DOWNLOAD_URL` parses.
- [ ] **Step 2: Run** `pnpm --filter api test -- issue-invite config`. Expected: FAIL.
- [ ] **Step 3: Implement.** Remove `appDownloadUrl` from the settings port, the config schema and every test env; add the audience parameter.
- [ ] **Step 4: Run the backend gate.** Expected: pass; openapi unchanged.
- [ ] **Step 5: Commit** `feat(api): invite message without a download link`.

### Task 2: Backend: whether a mosque's manager has joined

**Files:**
- Modify: `packages/contracts/src/mosques.ts` (`mosqueSchema` gains `managerJoined: z.boolean()`), `apps/api/src/modules/mosques/presentation/mosque.presenter.ts`, and the mosques read model that loads the manager (it adds the manager account's `passwordHash !== null`).
- Test: `test/e2e/mosques.e2e-spec.ts`, the presenter or use-case spec that builds `ManagedMosque`.
- Regenerate: `apps/api/openapi.json`, `apps/mobile/packages/sunbula_api`.

**Interfaces:**
- Produces: `MosqueResponse.managerJoined: boolean` on every endpoint that returns a mosque (list, create, rename, deactivate, reactivate, change manager).

- [ ] **Step 1: Failing e2e tests** in `mosques.e2e-spec.ts`: `a new mosque's manager has not joined` (create → `managerJoined === false`); `the manager has joined once they redeem` (redeem the invite → `GET /admin/mosques` shows `true`); `a manager who already had a password has joined at once` (change manager to an account with a password → `true`).
- [ ] **Step 2: Run** `pnpm --filter api test:e2e -- mosques`. Expected: FAIL.
- [ ] **Step 3: Implement.** One query for the list; no query per mosque.
- [ ] **Step 4: Run the backend gate**, `pnpm --filter api openapi`, then regenerate the Dart client and run the mobile gate. Expected: pass.
- [ ] **Step 5: Commit** `feat(api): mosques say whether their manager has joined` and, separately, `chore(mobile): regenerate API client for managerJoined`.

### Task 3: Backend: admins and the owner admin

**Files:**
- Create: migration `owner_admin` (`Account.isOwnerAdmin Boolean @default(false)`); `src/modules/identity/application/admins/{list-admins,add-admin,reissue-admin-invite,revoke-admin}.use-case.ts` with specs; `presentation/admin-admins.controller.ts`, `admin-admins.dto.ts`; `packages/contracts/src/admins.ts` (exported from the package index); `test/e2e/admin-admins.e2e-spec.ts`.
- Modify: `domain/account.ts` (`isOwnerAdmin`, `makeOwnerAdmin()`, `demoteFromPlatformAdmin()` which throws for the owner), `create-admin.use-case.ts` (also calls `makeOwnerAdmin()`), `prisma-account.repository.ts`, `identity.module.ts`, `src/cli/create-admin.ts` (usage line says it creates or resets the owner admin).

**Interfaces:**
- Consumes: `IssueInviteService.issue(accountId, issuedBy, 'ADMIN')` (Task 1); `AccessPolicy.assertPlatformAdmin`; `RefreshTokenRepository.revokeAllForAccount(accountId, at)`.
- Produces (contracts, `admins.ts`):

```ts
export const adminSchema = z.object({
  accountId: z.string(),
  phone: z.string(),            // E.164
  fullName: z.string().nullable(),
  hasPassword: z.boolean(),
  isOwner: z.boolean(),
});
export const addAdminRequestSchema = z.object({ phone: phoneSchema, fullName: personNameSchema });
export const addAdminResponseSchema = z.object({ admin: adminSchema, invite: issuedInviteSchema.optional() });
```

- Routes (all platform admin only, 403 `NOT_ALLOWED` otherwise):
  - `GET /api/v1/admin/admins` → `Admin[]`, owner first, then by name.
  - `POST /api/v1/admin/admins` → `AddAdminResponse` (201). Creates or finds the account by phone, sets the name only if it has none, promotes it; an invite with audience `'ADMIN'` only when it has no password. An account that is already an admin → 409 `ALREADY_ADMIN`.
  - `POST /api/v1/admin/admins/:accountId/invite` → `IssuedInvite`. 404 `ACCOUNT_NOT_FOUND` if not an admin; 403 `OWNER_ADMIN` for the owner admin.
  - `POST /api/v1/admin/admins/:accountId/revoke` → 204. 409 `CANNOT_REVOKE_SELF` for the actor; 403 `OWNER_ADMIN` for the owner; 404 `ACCOUNT_NOT_FOUND` if not an admin. Clears `isPlatformAdmin`, revokes all its refresh tokens, keeps its other roles.
- `POST /admin/accounts/:id/invite` keeps refusing any admin (unchanged).

- [ ] **Step 1: Failing tests.**
  - Unit: `create-admin makes the owner admin`; `create-admin on the owner resets its password`; `the owner admin cannot be demoted`; `add-admin promotes an existing teacher and keeps the role`; `add-admin issues an ADMIN invite only without a password`; `add-admin on an admin is ALREADY_ADMIN`; `reissue refuses the owner`; `revoke refuses self`; `revoke refuses the owner`; `revoke revokes refresh tokens`.
  - E2E: `non-admin gets 403 on every admins route`; `an added admin redeems the code and can list mosques`; `a revoked admin's next request is 403` (same access token, since admin checks read the database); `the list puts the owner first`; `the admin invite message names the dashboard`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement.** Each use case runs in one transaction and locks the account row (`findByIdForUpdate`), as `AdminIssueInviteUseCase` does.
- [ ] **Step 4: Run the backend gate** and openapi; regenerate the Dart client and run the mobile gate (the app ignores the new routes).
- [ ] **Step 5: Commit** `feat(api): admins and the owner admin` and `chore(mobile): regenerate API client for admins`.
- [ ] **Step 6: PR** for Tasks 1–3; merge when CI is green.

### Task 4: Dashboard scaffold, design system, API client and CI

**Files:** everything under `apps/admin` listed for Task 4 in File Structure; `.github/workflows/ci.yml`; `.dependency-cruiser.cjs`; root `eslint.config.mjs` (lint `apps/admin` with the React and hooks plugins).

**Interfaces:**
- Produces:
  - `api<T>(path: string, init: { method?: string; body?: unknown; schema: z.ZodType<T> }): Promise<T>` in `core/api/client.ts`. Adds `Authorization` from the session; on 401 refreshes once (`POST /api/v1/auth/refresh`) and retries; parses with `schema`; throws `ApiError`.
  - `class ApiError extends Error { code: string; status: number }` and `errorMessage(e: unknown): string` (Arabic) in `core/api/errors.ts`. Codes without a mapping and network failures get the generic messages.
  - Design components: `ArchedHeader({ title, hint?, tabs?, onBack? })`, `Sheet({ open, onClose, title, children, guardClose? })`, `Button({ tone: 'night' | 'outline' | 'whatsapp' | 'danger', busy?, ... })`, `Field({ label, error?, ...input })`, `Pill({ tone: 'ok' | 'wait' | 'off' })`, `Card`, `Shimmer`, `Veil`, `useSnackbar()`.
  - `session` interface (implemented in Task 5) imported by the client as `getAccessToken()`, `refresh(): Promise<boolean>`, `signOut(reason?)`.

- [ ] **Step 1: Failing tests** (Vitest, msw):
  - `client.test.ts`: `adds the bearer token`; `refreshes once on 401 and retries`; `signs out when the refresh fails`; `two requests that both get 401 share one refresh`; `a response that fails the schema is an ApiError UNEXPECTED`; `the API's error envelope becomes its code`.
  - `errors.test.ts`: `NOT_ALLOWED`, `MOSQUE_ACTIVE`, `ACCOUNT_ALREADY_ACTIVE`, `OWNER_ADMIN`, `CANNOT_REVOKE_SELF`, `ALREADY_ADMIN`, `INVALID_PHONE`, `ACCOUNT_NOT_FOUND`, offline: each maps to its Arabic message.
  - `design.test.tsx`: `Sheet with guardClose asks before closing`; `Button busy is disabled and announces it`.
  - `tokens.test.ts`: no `#` colour literal in `src/**/*.{ts,tsx,css}` outside `core/design/tokens.css`.
- [ ] **Step 2: Run** `pnpm --filter admin test`. Expected: FAIL.
- [ ] **Step 3: Implement** the Vite app, tokens, fonts, components and client; add the dependency-cruiser rule (`features/*` may not import another feature; nothing outside `features/*/api.ts` and `core/api` imports `core/api/client`); add the CI `admin` job (paths `apps/admin/**`, `packages/**`, root config files) running the dashboard gate, and add it to `ci-ok`'s `needs`.
- [ ] **Step 4: Run** the dashboard gate. Expected: pass.
- [ ] **Step 5: Commit** `feat(admin): scaffold, design system and API client`.

### Task 5: Sign-in, first sign-in with a code, session

**Files:** `core/session/{session,idle}.ts`, `core/format/{phone,dates}.ts`, `features/auth/*`, router wiring; tests beside each.

**Interfaces:**
- Consumes: `api`, `ApiError` (Task 4); contracts `loginRequestSchema`, `redeemRequestSchema`, token and `me` schemas.
- Produces: `RequireAdmin` route guard; `useSession(): { me: MeResponse; signOut(): void }`; `normalizePhone(input: string): string` (Arabic-Indic and Persian digits to ASCII, strips spaces and dashes; the API parses the rest); `formatDate(iso: string): string` (Arabic date in `Asia/Damascus`).

- [ ] **Step 1: Failing tests:**
  - `phone.test.ts`: `'٠٩٤٤ ٥٥٥-٧٧٧'` → `'0944555777'`; `'+963 944 555 777'` → `'+963944555777'`.
  - `session.test.ts`: `the refresh token is in sessionStorage, the access token is not stored`; `30 minutes idle signs out and calls logout`; `activity resets the idle timer`.
  - `SignInPage.test.tsx`: `signs in an admin and lands on the mosques`; `a non-admin is signed out with a message`; `wrong password shows the API's message under the form`; `the button is busy while signing in`.
  - `RedeemPage.test.tsx`: `phone, code and a new password sign in` (password policy errors from the API shown under the password field); `an expired code says so`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** Sign-in page in style A with "لدي رمز دعوة" linking to the redeem page.
- [ ] **Step 4: Run** the dashboard gate. Expected: pass.
- [ ] **Step 5: Commit** `feat(admin): sign-in, first sign-in with a code and session`.

### Task 6: Mosques: list, add, code, mosque page

**Files:** `features/mosques/{MosquesPage,AddMosqueSheet,CodeSheet,MosquePage,ConfirmSheet,api}.tsx`; tests beside each.

**Interfaces:**
- Consumes: Task 4 components and client; Task 5 `normalizePhone`, `formatDate`; contracts mosque schemas (with `managerJoined`).
- Produces: `CodeSheet({ invite: IssuedInviteResponse, title, to: { name, phone } })`, reused by Tasks 7 and 8; `ConfirmSheet({ title, body, confirmLabel, tone, onConfirm })`, reused by Tasks 7 and 8.

- [ ] **Step 1: Failing tests:**
  - `MosquesPage.test.tsx`: `cards show manager, phone and status` (three statuses from `status` and `managerJoined`); `search filters by mosque name and by phone, Arabic digits included`; `empty list shows the empty state`; `loading shows shimmer`; `offline shows the failure view with retry`.
  - `AddMosqueSheet.test.tsx`: `adds and shows the code with WhatsApp and copy`; `the add button is disabled while the request runs` (one POST for two clicks); `INVALID_PHONE shows under the phone field`; `closing after the code asks first`.
  - `MosquePage.test.tsx`: `rename after confirm`; `new code for the manager shows the code sheet`; `ACCOUNT_ALREADY_ACTIVE explains the manager already has a password and points to the accounts tab`; `change manager shows a code when one is returned, and a plain success when not`; `deactivate asks, then shows موقوف`; `reactivate asks, then shows مفعّل`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement** from the approved mockups (`add-flow.html` screens 1–3).
- [ ] **Step 4: Run** the dashboard gate. Expected: pass.
- [ ] **Step 5: Commit** `feat(admin): mosques, invites and the mosque page`.

### Task 7: Deactivated mosques' students and the accounts tab

**Files:** `features/mosques/{DeactivatedStudents,TransferCodeSheet}.tsx`, `features/accounts/{AccountsPage,api}.tsx`; tests beside each.

**Interfaces:**
- Consumes: `CodeSheet`, `ConfirmSheet` (Task 6); contracts `adminAccountSchema`, transfer code and student list schemas.

- [ ] **Step 1: Failing tests:**
  - `DeactivatedStudents.test.tsx`: `only a deactivated mosque lists its students`; `transfer code shows the code with copy and its expiry`; `MOSQUE_ACTIVE (reactivated meanwhile) says so and refreshes the page`.
  - `AccountsPage.test.tsx`: `finds an account and lists its roles as lines` (teacher, manager, guardian in plain Arabic); `unknown number says no account`; `sends a new code after confirm`; `an admin account shows no button and points to the admins tab`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement** from the approved mockup (`extra-jobs.html`).
- [ ] **Step 4: Run** the dashboard gate. Expected: pass.
- [ ] **Step 5: Commit** `feat(admin): transfer codes and account access`.

### Task 8: Admins tab, end-to-end run and docs

**Files:** `features/admins/{AdminsPage,AddAdminSheet,api}.tsx` with tests; `e2e/dashboard.spec.ts`, `playwright.config.ts`, `tool/run_e2e.sh`; `apps/admin/README.md`; `apps/mobile/docs/screens.md`-style index `apps/admin/docs/screens.md`.

**Interfaces:**
- Consumes: Task 3 routes and contracts `admins.ts`; `CodeSheet`, `ConfirmSheet`.

- [ ] **Step 1: Failing tests:**
  - `AdminsPage.test.tsx`: `lists admins with the owner first and marked`; `waiting for first sign-in shows for an admin without a password`; `add shows the code; ALREADY_ADMIN says so`; `no remove or new-code button for the owner or for yourself`; `remove asks, then the admin is gone`; `two clicks on new code issue one`.
  - `e2e/dashboard.spec.ts` (Playwright, local Docker API, a throwaway owner admin created with the CLI): sign in → add a mosque (60-character name) → code shown → deactivate → transfer code for a seeded student → account lookup and new code → add an admin → sign out → redeem as the new admin → remove nobody (owner protected). Screenshots at 1280×800 and 390×844 with no horizontal scroll.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement** the admins tab; the README covers setup, the dev proxy, tests, the end-to-end run, the Content-Security-Policy the proxy must send (`default-src 'self'; img-src 'self' data:; font-src 'self'; style-src 'self'; connect-src 'self'; frame-ancestors 'none'`), and that production hosting is in the production guide.
- [ ] **Step 4: Run** the dashboard gate, the backend gate and `tool/run_e2e.sh`. Expected: pass.
- [ ] **Step 5: Commit** `feat(admin): admins, end-to-end run and docs`.
- [ ] **Step 6: PR** for Tasks 4–8 with the list of provisional strings for the owner's approval; merge when CI is green and the owner has approved the copy.
