# Sunbula platform admin dashboard: design

Plan 3 in the original spec (`2026-11-04-sunbula-design.md` §11). Agreed with the owner on
2026-11-12. The visual choices were made from mockups in the brainstorming session
(`.superpowers/brainstorm/`, not committed); the approved look is described below.

## 1. Why

Everything after a mosque exists (circles, teachers, students, parents) happens in the phone
app. Getting a mosque onto the platform does not: today the only way is to call the API by hand.
A real pilot cannot start until someone without a terminal can add a mosque and hand its manager
a code. The dashboard is that tool, plus the few jobs the platform reserves for its admin.

**Success:** the owner (or whoever holds the admin login) adds a mosque and sends its manager an
invite on WhatsApp in under a minute, and can resolve "I can't get in" without asking a developer.

## 2. Who uses it

Whoever holds a platform admin login. All admins have the same powers, with one exception: the
**owner admin**, the account the owner creates on the server, can never be removed (§3 goal 7).
It is used on a laptop or desktop browser; a phone must work well enough for an emergency (no
horizontal scrolling, every action reachable), but is not the design target.

## 3. Goals

1. **Sign in** with a phone number and password (the API's existing `POST /auth/login`). Only an
   account that is a platform admin gets in; anyone else sees a clear refusal.
2. **Mosques list:** every mosque, with its manager's name and phone and its status: active,
   **waiting for the manager** (the manager has not signed in yet), or deactivated. Search by
   mosque name or manager phone. An "add a mosque" button.
3. **Add a mosque:** mosque name, manager's name, manager's phone. On success the invite code is
   shown at once with **send on WhatsApp** (opens the API's `whatsappUrl`) and **copy message**,
   with its expiry date. The code is shown only this once; a new one can be issued later.
4. **A mosque's page** (from the list): manager and status, and these actions, each confirmed
   before it runs:
   - rename the mosque;
   - send the manager a new code (`POST /admin/mosques/:id/manager/invite`);
   - change the manager (new name and phone; shows a code when the API returns one);
   - deactivate the mosque (keeps every record) or reactivate it.
5. **Deactivated mosque's students:** on a deactivated mosque's page, its students
   (`GET /admin/mosques/:id/students`), each with "transfer code"
   (`POST /admin/students/:id/transfer-codes`). The code is shown with copy, like the phone app's
   manager transfer screen; it is given to the parent to bring to the new mosque.
6. **Forgot password (accounts):** type a phone number (`GET /admin/accounts?phone=`), see whose
   account it is and their roles, and send a new code (`POST /admin/accounts/:id/invite`), with the
   same WhatsApp and copy buttons. Using it, they choose a new password. The lookup returns the
   account's name, `hasPassword` and its roles (only those in active mosques and circles), shown
   as plain lines ("معلّم في مسجد النور"). An unknown number (404 `ACCOUNT_NOT_FOUND`) says so. A
   platform admin's account is shown without the button, with a note pointing to the admins tab.
7. **Admins** (owner, 2026-11-12), a third header tab **المشرفون**:
   - **List** the admins: name, phone, "waiting for first sign-in" when they have no password yet,
     and the owner admin marked as such.
   - **Add an admin** the same way as a mosque's manager: name and phone, then the code with
     "send on WhatsApp" and "copy message". An existing account (say, a teacher) can be made an
     admin; it keeps its other roles.
   - **Send a new code** to an admin who is not the owner admin (lost password or expired code).
   - **Remove an admin**, after confirming. Never yourself, and **never the owner admin**. Removing
     ends that account's admin sessions at once; its other roles (teacher, parent) are kept.
8. **First sign-in with a code:** the sign-in page has "I have a code" (phone, code, then a new
   password, via the existing `POST /auth/redeem`), for a newly invited admin. After it, the
   dashboard checks the admin role like any sign-in.
9. **Sign out**, and automatic sign-out after a period without activity.

## 4. Non-goals

- Anything a manager, teacher or parent does in the phone app (circles, students, records).
- Platform statistics, reports or charts.
- Admins with different powers (beyond the owner admin's protection), or an audit screen.
- Email sign-in, or a "forgot password" link on the sign-in page. An invited admin who forgets
  their password gets a new code from another admin. The owner admin's password is reset only on
  the server, with the CLI (`cli:create-admin`, which sets the password).
- Deleting a mosque or any record.
- Editing the Quran text (nobody can).

## 5. Anti-goals

- Anything that sends a code without the admin pressing send in WhatsApp themselves.
- A code shown again after its sheet is closed (codes are stored hashed; a new one is issued).
- An action that changes a mosque without a confirmation step.
- An admin session that survives on a shared computer after the browser tab is closed.

## 6. Look (owner's choice: "A, like the phone app")

The approved premium style of the phone app, laid out for a wide screen: the night-green arched
header with the faint pattern, Reem Kufi titles, Readex Pro text, ivory background, white cards
with soft borders, night buttons with gold-pale text, the app's leaf, gold and rose for status.
Arabic only, right to left. The header holds the page title and, on the main pages, a switch
between **المساجد** (mosques) and **الحسابات** (accounts). Forms and code results open as centred
sheets over the page. Status pills: مفعّل (leaf/emerald), بانتظار المدير (gold), موقوف (rose).

The colours and type come from the phone app's tokens (`apps/mobile/lib/core/design/tokens.dart`),
copied once into the dashboard's own tokens; there is no shared design package.

Screens agreed from mockups: the mosques list as cards; the add form; the code result; the
mosque page with its action list; the accounts search; a deactivated mosque's students. Any other
copy or screen (sign-in, empty states, errors, confirmations) follows the same style and is
marked provisional for the owner's approval, as in the phone app.

## 7. Changes to the API

1. **Manager joined:** add `managerJoined: boolean` to the mosque response (`mosqueSchema`):
   true once the manager's account has a password (the same fact as `hasPassword` on the
   account lookup). It drives the "waiting for the manager" pill.
   The data is already in the database; no new table.
2. **Invite message without a download link** (owner, 2026-11-12). The message becomes:

   > السلام عليكم، تمت دعوتك إلى تطبيق سنبلة لمتابعة حلقات تحفيظ القرآن الكريم.
   > رمز الدعوة: {code}
   > افتح تطبيق سنبلة وأدخل رقم هاتفك ورمز الدعوة.

   This applies to every invite (managers, teachers, parents). `APP_DOWNLOAD_URL` is removed from
   the config and `.env.example`. The phone app shows the API's message as given and needs no change.

3. **Owner admin:** the account created by `cli:create-admin` is marked the owner admin (a flag on
   the admin role). The CLI is the only way to create or change it. Running the CLI on an existing
   owner admin resets its password.
4. **Admins:** `GET /admin/admins` (list), `POST /admin/admins` (name and phone: creates or finds
   the account, gives it the admin role, issues an invite unless it already has a password),
   `POST /admin/admins/:accountId/invite` (new code; refused for the owner admin) and
   `POST /admin/admins/:accountId/revoke` (refused for yourself and for the owner admin; revokes
   the account's refresh tokens). Today `POST /admin/accounts/:id/invite` refuses every admin; it
   keeps doing so, and the accounts tab points to the admins tab for them.
5. **Admin invite message:** same as §7.2, except the last line reads
   "افتح لوحة إدارة سنبلة وأدخل رقم هاتفك ورمز الدعوة." (provisional, for the owner's approval).

All of these follow the backend's usual gate (tests, openapi regenerated with no diff afterwards) and the
phone app's API client is regenerated.

## 8. How it is built (builder's calls, agreed by the owner: "you do it")

- **Where:** `apps/admin` in this monorepo (pnpm workspace), React with TypeScript, built with
  Vite. Its own lint, typecheck and tests, run by a new CI job beside `api` and `mobile`, in the
  same path-filtered style.
- **API types:** the dashboard imports the request and response schemas from the existing
  `contracts` package (zod), so a breaking API change fails the dashboard's typecheck. Responses
  are parsed with those schemas at the boundary.
- **Sign-in session:** the access token is kept in memory and the refresh token in
  `sessionStorage`, so closing the tab ends the session (anti-goal above). After 30 minutes without
  activity the dashboard signs out and revokes the refresh token (`POST /auth/logout`). On a
  successful sign-in, the dashboard checks `GET /me` for the platform admin role and signs out
  anyone else with a clear message.
- **Same origin:** the dashboard is served from the same origin as the API (the reverse proxy
  sends `/api/*` to the API), so the API needs no CORS. Locally, Vite's dev server proxies
  `/api` to the API. A strict Content-Security-Policy (self only, plus Google Fonts if used; or
  bundle the two fonts, preferred) is set by the proxy and documented.
- **Structure:** feature folders (`mosques`, `accounts`, `auth`) with the same layering as the
  other apps: UI components, state and API calls kept apart, API access behind one module so
  pages never call `fetch` directly. A dependency-cruiser rule enforces it.
- **Tests:** unit tests for state and API mapping; component tests (Testing Library) for every
  screen and flow above, in Arabic, including failures (offline, refused, 409s such as
  `MOSQUE_ACTIVE` and `ACCOUNT_ALREADY_ACTIVE`); one end-to-end run against the local Docker API
  (Playwright) covering sign-in, add a mosque, code shown, deactivate, transfer code, account
  reset. The end-to-end run is local only, like the phone app's journey.
- **Errors and loading:** the API's error codes map to Arabic messages, the way the phone app does;
  loading and failure states follow the app's feedback rule (shimmer for pages, a veil for actions,
  a snackbar for server failures, field messages for form validation).
- **Hosting:** documented in the production guide (separate work): the static build behind the
  same reverse proxy as the API, at `admin.<domain>` or a path, with HTTPS.

## 9. Left to the builder

- Exact wording of provisional copy (marked for the owner's approval).
- The idle timeout's exact behaviour (warning before sign-out or not).
- Component library choice, if any (none required; plain CSS modules with the tokens is fine).
- Pagination: not needed at pilot scale; the list loads all mosques. Revisit past a few hundred.

## 10. Open items outside this work

- Font licence for the phone app's mushaf fonts (unchanged).
- Production server and the dashboard's hosting (production guide).
- **Creating the owner admin on production:** the owner chooses the phone number and password and
  runs the CLI themselves. The builder stops and tells the owner when that step is reached, and
  never creates or sees the real password. Local and test runs use throwaway accounts.
