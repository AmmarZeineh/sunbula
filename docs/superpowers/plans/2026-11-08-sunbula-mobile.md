# Sunbula Mobile App Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** One Flutter app (Android and iOS) for mosque managers, teachers and parents. It works offline in class and syncs later. It follows the approved premium visual system and comes with the backend changes it needs.

**Architecture:**
- **Backend first:** offline-sync writes keyed by circle and date, a history of teacher assignments, validity checked at the time a record was made, and transfer-code ownership. Changes follow the existing NestJS Clean Architecture.
- **App:** `apps/mobile` uses Clean Architecture per feature (domain, data, presentation).
  - bloc for state, get_it for dependency injection, and a dio client generated from `apps/api/openapi.json`.
  - A drift database holds cached reads and an outbound sync queue. One `SyncEngine` drains the queue.
  - The mushaf is drawn by one `MushafPageRenderer` interface with two implementations: glyph-exact and fallback.

**Tech Stack:**
- Backend: NestJS 11, Prisma 6, PostgreSQL 16 (existing).
- App: Flutter 3.44 / Dart 3.12 with these packages:
  - flutter_bloc;
  - get_it;
  - freezed and json_serializable;
  - dio;
  - drift (SQLite);
  - go_router;
  - flutter_secure_storage;
  - connectivity_plus;
  - firebase_core and firebase_messaging;
  - url_launcher;
  - gen-l10n (flutter_localizations, intl).
- API client: openapi-generator `dart-dio`.

**Spec:**
- `docs/superpowers/specs/2026-11-08-sunbula-mobile-design.md` (the mobile spec).
- `docs/superpowers/specs/2026-11-04-sunbula-design.md` (the platform spec).

Both travel with this plan.

## Global Constraints

- All code, identifiers, comments, commits and Markdown are in English. Every user-facing string is Arabic and lives in `apps/mobile/lib/l10n/app_ar.arb`. No hardcoded UI strings in Dart.
- **Platforms:**
  - Android and iOS from one codebase, with no Android-only plugins or APIs.
  - The iOS project must build (`flutter build ios --no-codesign --simulator`) in every task that touches native config.
- **Application id:** `com.sunbula.app` for both platforms. The owner must confirm it before Task 3 (see the handoff note).
- **Clean Architecture:**
  - `lib/features/*/domain/**` imports only Dart, `freezed_annotation`, `meta` and other domain code (errors are sealed result types, no functional-programming library).
  - It must not import `package:flutter`, dio, drift, `sunbula_api`, or any `data/` or `presentation/` path.
  - `presentation/` must not import `data/`.
  - Enforced by `test/architecture_test.dart`, which runs in every task's gate.
- **Visual system (owner rule, applies to every screen):** use the tokens and components from Task 3, never raw colors or `TextStyle`s in feature code.
  - Colors:
    - `night #0B3B2E`, `emerald #136B4C`, `leaf #E2EEE7`;
    - `ivory #F5F7F2`, `gold #C29A4B`, `goldPale #EADBB8`;
    - `ink #10231B`, `mute #5F6F67`, `rule #DCE4DF`;
    - `rose #B23A36`.
  - Fonts: Reem Kufi for headings, Readex Pro for UI text, and the mushaf fonts only for Quran text.
- **Mockup gate:** a screen not shown in the approved mockups (mobile spec section 4) is built only after the owner approves its HTML mockup in Task 6.
- RTL everywhere (`Locale('ar')`). Eastern Arabic numerals in UI copy, formatted through `intl` with locale `ar`.
- **Time:** "today", session dates and month boundaries use **Asia/Damascus**, regardless of the device's time zone. Every timestamp sent to the API is ISO-8601 UTC.
- **Quran:**
  - The Madani mushaf, 604 pages, Hafs; 114 surahs, 6236 ayahs.
  - A mistake is stored as `(surah, ayah, wordIndex)`.
  - Quran text is read-only and bundled.
- **Offline and sync (owner rules):**
  - every class write works offline and is queued with a client UUID;
  - records are accepted however late they arrive;
  - the teacher's record beats a manager entry made before it arrived;
  - a manager correction made after it arrived stands;
  - recitations from both are both kept;
  - sign-out is refused while records are unsent.
- **API error codes:** every code the app shows maps to an Arabic message in `app_ar.arb` (key `error_<CODE>`). An unknown code shows `error_UNKNOWN`.
- **Gates:**
  - Backend tasks: `pnpm typecheck && pnpm lint && pnpm lint:arch && pnpm test && pnpm test:e2e && pnpm --filter api openapi`, with no diff on a second openapi run.
  - Mobile tasks: `cd apps/mobile && dart run build_runner build --delete-conflicting-outputs && flutter analyze --fatal-infos && flutter test`, and `dart format --set-exit-if-changed lib test`.
- Git: branch `feat/mobile`. Never push. One commit per task, with the message given in the task.

## Review Focus

1. **A phone offline for days, with expired tokens, killed mid-sync.**
   - Expected: on reconnect the queue refreshes tokens, sends everything in order, and never duplicates. An item sent and killed before its response replays as the same write.
   - Tests: Task 8 (`replays item after crash without duplicate`); Task 1 (repeat clientRecordId is a no-op).
2. **A wrong clock on the teacher's phone.**
   - Expected: a `recordedAt` in the future is refused by the server with a specific code. The item is kept in a "couldn't send" list, never dropped.
   - Tests: Task 1 (`RECORDED_AT_IN_FUTURE` with more than 5 minutes of skew); Task 8 (permanent failure goes to the failed list).
3. **Device time zone not Damascus.**
   - Expected: at 21:30 UTC the session date is the next Damascus day, even on a phone set to UTC or Europe/Berlin.
   - Tests: Task 4 (`DamascusClock.today` cases at 20:30 and 21:30 UTC in winter and summer).
4. **Two phones (teacher and manager) recording the same class offline.**
   - Expected: one session; teacher attendance wins; both recitations kept; a manager correction after the sync stands.
   - Tests: Task 1, the e2e `offline-sync.e2e-spec.ts` scenarios.
5. **Long Arabic names, mixed digits, large text.**
   - Expected: the class screen rows, the next card and the tab bar never overflow at text scale 1.3 on a 320-pt-wide screen.
   - Tests: Task 3 (component goldens at 1.3) and Task 9 (class screen widget test at 320×690, scale 1.3, a 40-character name).

---

## File Structure

```
apps/api/                         (existing; Tasks 1–2 add files inside existing modules)
  prisma/migrations/<new>/        CircleTeacherAssignment, AttendanceRecord.clientRecordId
  src/modules/circles/…           teacher-assignment history (domain + repository + port)
  src/modules/attendance/…        date-keyed sync endpoint, conflict rule
  src/modules/recitation/…        recordedAt + sessionDate on submit
  src/modules/students/…          transfer-code ownership, admin release
packages/quran-data/src/export-mobile.ts   builds dist/mushaf-pages-v1.json for the app
apps/mobile/
  pubspec.yaml, analysis_options.yaml, l10n.yaml, build.yaml
  assets/fonts/ (ReemKufi, ReadexPro)  assets/mushaf/ (pages json, fonts once supplied)
  packages/sunbula_api/           generated dart-dio client (committed; regenerated by tool/)
  tool/generate_api.sh
  lib/main.dart
  lib/app/                        app.dart, router.dart, di.dart
  lib/l10n/app_ar.arb
  lib/core/design/                tokens.dart, theme.dart, widgets/ (one widget per file)
  lib/core/time/                  damascus_clock.dart
  lib/core/network/               dio_factory.dart, auth_interceptor.dart, api_failure.dart
  lib/core/storage/               token_store.dart
  lib/core/db/                    app_database.dart (+ tables/)
  lib/core/sync/                  outbox_item.dart, outbox_repository.dart, sync_engine.dart
  lib/features/<feature>/{domain,data,presentation}/
     auth, roles, mushaf, class_session, recitation, student_record,
     manager, parent, account, notifications
  test/ (mirrors lib/), test/architecture_test.dart, integration_test/
  docs/ios-release.md
```

---

### Task 1: Backend: offline-sync writes

**Files:**
- Modify: `apps/api/prisma/schema.prisma`, plus a new migration:
  - add `CircleTeacherAssignment { id, circleId, accountId, startedAt, endedAt? }`, backfilled with one open row per circle from `createdAt`;
  - add `AttendanceRecord.clientRecordId String? @unique @db.Uuid`.
- Modify: `apps/api/src/modules/circles/` so that assigning or changing a teacher closes and opens assignment rows in the same transaction. Add `AccessReadPort.wasTeacherOf(accountId, circleId, at: Date): Promise<boolean>`.
- Create: `apps/api/src/modules/attendance/application/sync-attendance.use-case.ts`, plus a route in `attendance.controller.ts`.
- Modify: `apps/api/src/modules/recitation/application/submit-recitation.use-case.ts` and its DTO and contract.
- Modify: `packages/contracts/src/attendance.ts` and `recitation.ts`.
- Test:
  - `apps/api/src/modules/attendance/application/sync-attendance.use-case.spec.ts`;
  - `apps/api/test/e2e/offline-sync.e2e-spec.ts`.

**Interfaces:**
- Produces `PUT /api/v1/circles/{id}/sessions/{date}/attendance`. Body:
  `{ records: [{ clientRecordId: uuid, studentId: uuid, status, recordedAt: ISO }] }` (1–200 records).
  - Opens the session if it doesn't exist. The kind is `SCHEDULED` on a schedule day, otherwise `EXTRA`.
  - `date` has **no lower bound**. A `date` after today in Damascus gets 400 `SESSION_DATE_IN_FUTURE`.
  - Each `recordedAt` must be ≤ now + 5 min (else 400 `RECORDED_AT_IN_FUTURE`) and its Damascus date must equal `date` (else 400 `RECORDED_AT_NOT_ON_DATE`).
  - Response: 200 with the session sheet (the same shape as `GET …/sessions/{date}`).
- Produces in `submitRecitationRequestSchema`: optional `recordedAt` (same bounds as above) and optional `sessionDate` (the student's circle at `recordedAt`, session opened if missing). `sessionId` and `sessionDate` are mutually exclusive (400 `SESSION_REF_CONFLICT`).
- **Authorization at record time:** the actor passes if, at `recordedAt`:
  - they were the circle's teacher (`wasTeacherOf`), or they are now the manager of its mosque;
  - and the student had an enrollment in that circle covering `recordedAt`.
  - The mosque must not be deactivated (writes) and the circle must not be archived *at arrival*. This is my call: a closed mosque or archived circle refuses new data.
- **Conflict rule for each attendance record, in order:**
  1. if `clientRecordId` was already applied → no-op;
  2. else if there is no existing record → create;
  3. else if the actor was the circle's teacher at `recordedAt` and the existing record's `recordedBy` is a different account → replace (write a Revision, ignore the EditWindow);
  4. else apply the existing EditWindow rules, with the window measured from the existing record's `recordedAt`.
- An ABSENT outcome enqueues `ABSENCE_RECORDED` exactly as today.

- [ ] **Step 1: Write the failing unit tests** in `sync-attendance.use-case.spec.ts`:
  - `creates session and records for a past date beyond 7 days`;
  - `repeat clientRecordId is a no-op even after a manager correction`;
  - `teacher record replaces manager record made earlier`;
  - `manager correction after teacher sync stands and a teacher retry does not undo it`;
  - `teacher replaced before sync: record made while teacher is accepted`;
  - `record after teacher was replaced is 403 NOT_ALLOWED`;
  - `student moved circle after recordedAt is still accepted`;
  - `recordedAt more than 5 minutes ahead is 400 RECORDED_AT_IN_FUTURE`;
  - `recordedAt on another Damascus date is 400 RECORDED_AT_NOT_ON_DATE`;
  - `future date is 400 SESSION_DATE_IN_FUTURE`.
- [ ] **Step 2: Run** `pnpm --filter api test -- sync-attendance`. Expected: FAIL (module not found).
- [ ] **Step 3: Implement** the schema and migration, the teacher-assignment history, and `SyncAttendanceUseCase.execute(actor, { circleId, date, records }): Promise<SessionSheet>`.
  - Locks: Circle (FOR NO KEY UPDATE) → Session → Student rows, sorted by id.
- [ ] **Step 4: Recitation submit.**
  - Add unit tests: `accepts recordedAt days ago and notifies on arrival`, `sessionDate resolves the circle session at recordedAt`, `sessionId with sessionDate is 400 SESSION_REF_CONFLICT`, `manager and teacher recitations for the same day are both kept`.
  - Implement.
- [ ] **Step 5: E2E** `offline-sync.e2e-spec.ts`:
  - two actors (teacher and manager) for the same circle and date, sent in both orders;
  - the teacher is replaced between recording and sync;
  - a 10-day-old class syncs;
  - the outbox has one `ABSENCE_RECORDED` per absent student.
- [ ] **Step 6: Run the backend gate.** Regenerate `openapi.json`. Expected: all pass, and a second openapi run gives no diff.
- [ ] **Step 7: Commit** `feat(api): offline sync writes keyed by circle and date`.

### Task 2: Backend: transfer-code ownership

**Files:**
- Modify: `apps/api/src/modules/students/application/create-transfer-code.use-case.ts` and its spec; `apps/api/src/shared/application/access-policy.ts` (`transferReleaseRole`).
- Create: an admin route `POST /api/v1/admin/students/{id}/transfer-codes` and `GET /api/v1/admin/mosques/{id}/students` (id, fullName, status), in an admin controller in the students module.
- Modify: `packages/contracts/src/students.ts`; e2e `transfers.e2e-spec.ts`.

**Interfaces:**
- `POST /students/{id}/transfer-codes`: only the manager of the student's current mosque, active or inactive student. A guardian gets 403 `NOT_ALLOWED`. If the mosque is deactivated → 409 `MOSQUE_DEACTIVATED`, with the message pointing to the admin.
- `POST /admin/students/{id}/transfer-codes`: platform admin only, and only when the student's current mosque is deactivated. Otherwise 409 `MOSQUE_ACTIVE`. Same code rules: 7 days, single use, newer revokes older.
- `GET /admin/mosques/{id}/students`: platform admin; that mosque's students (current mosque = id), sorted by fullName.

- [ ] **Step 1: Failing tests:**
  - `guardian can no longer create a transfer code`;
  - `manager creates code for inactive student`;
  - `manager of deactivated mosque gets 409 MOSQUE_DEACTIVATED`;
  - `admin creates code only for a deactivated mosque's student`;
  - `admin on active mosque gets 409 MOSQUE_ACTIVE`;
  - `non-admin on admin routes gets 403`.
- [ ] **Step 2: Run** them. Expected: FAIL.
- [ ] **Step 3: Implement.** Remove the guardian path, including its now-dead AccessReadPort methods.
- [ ] **Step 4: Run the backend gate** and regenerate openapi. Expected: pass, no diff.
- [ ] **Step 5: Commit** `feat(api): only managers and admins issue transfer codes`.

### Task 3: App scaffold, design system and architecture guard

**Files:**
- Create: `apps/mobile` with `flutter create --org com.sunbula --project-name sunbula --platforms android,ios`, renamed to the application id `com.sunbula.app`.
- Create: `analysis_options.yaml` (`flutter_lints` plus strict-casts, strict-inference, strict-raw-types; `public_member_api_docs` off), `l10n.yaml`, `lib/l10n/app_ar.arb`, `lib/app/app.dart`, `lib/app/di.dart`, `lib/main.dart`.
- Create: `assets/fonts/` with Reem Kufi (500, 600, 700) and Readex Pro (300–600) as OFL TTFs, with `assets/fonts/OFL.txt`.
- Create: `lib/core/design/tokens.dart` (`SunbulaColors`, `SunbulaType`, `SunbulaSpace`, `SunbulaRadius`), `lib/core/design/theme.dart` (`ThemeData sunbulaTheme()`), and in `lib/core/design/widgets/`:
  - `arched_header.dart` with `ArchedHeaderPatternPainter`;
  - `mihrab_tab_bar.dart`;
  - `lifted_card.dart`;
  - `section_header.dart`;
  - `monogram_avatar.dart`;
  - `offline_pill.dart`;
  - `primary_button.dart` and `outline_button.dart`.
- Create: `test/architecture_test.dart`, `test/core/design/widgets/*_test.dart` with goldens under `test/goldens/`.
- Modify: `.github/workflows/ci.yml`:
  - add a `mobile` filter (`apps/mobile/**`) and a `mobile` job: subosito/flutter-action pinned to an exact SHA with Flutter 3.44.4, `build_runner`, `flutter analyze --fatal-infos`, `flutter test`, `flutter build apk --debug`;
  - add `mobile` to `ci-ok`'s needs with the same rule as `api`.
- Modify: `.gitignore` for Flutter build outputs.

**Interfaces:**
- Produces:
  - `SunbulaColors.night`, `.emerald`, `.leaf`, `.ivory`, `.gold`, `.goldPale`, `.ink`, `.mute`, `.rule`, `.rose`.
  - Widgets:
    - `ArchedHeader({required String title, String? subtitle, Widget? trailing, List<Widget> children})`;
    - `MihrabTabBar({required List<MihrabTab> tabs, required int centerIndex, required int currentIndex, required ValueChanged<int> onTap})`, with `MihrabTab({required IconData icon, required String label})`;
    - `LiftedCard({required Widget child})`, which overlaps the header by 14 pt;
    - `OfflinePill({required int unsentCount, required bool online})`, which hides itself when online and nothing is unsent;
    - `MonogramAvatar(String name, {bool emphasized = false})`.
  - `GetIt sl` in `di.dart` with `Future<void> configureDependencies()`.
- Visual reference: `.superpowers/brainstorm/35635-1794141317/content/premium-nav.html` (option B) and `end-session.html`. The header pattern is 8-point stars in gold at 13% opacity. The arch edge is an elliptical clip.

- [ ] **Step 1: Write `architecture_test.dart`.** It walks `lib/features/**` and fails on any forbidden import (Global Constraints). It also checks that no feature file outside `core/design` uses `Color(0x` or `TextStyle(`.
- [ ] **Step 2: Write golden tests** for each widget, in RTL with the `ar` locale: text scale 1.0 and 1.3, 320-pt width, and a 40-character Arabic name in `MonogramAvatar` rows. Fonts are loaded in `flutter_test_config.dart`.
- [ ] **Step 3: Run** `flutter test`. Expected: FAIL (widgets missing).
- [ ] **Step 4: Implement** the scaffold, tokens, theme and widgets. Generate goldens with `flutter test --update-goldens`, then inspect them visually against the reference mockups and fix any differences before committing.
- [ ] **Step 5: Run the mobile gate** and `flutter build ios --no-codesign --simulator`. Expected: pass.
- [ ] **Step 6: Commit** `feat(mobile): scaffold, design system and architecture guard`.

### Task 4: API client, auth transport, time and error mapping

**Files:**
- Create: `apps/mobile/tool/generate_api.sh`, which runs openapi-generator-cli (a pinned version via `npx @openapitools/openapi-generator-cli@2.x` with generator version pinned in `openapitools.json`) with generator `dart-dio`, `pubName=sunbula_api`, output `packages/sunbula_api`.
- Create: `lib/core/network/dio_factory.dart`, `auth_interceptor.dart`, `api_failure.dart`; `lib/core/storage/token_store.dart`; `lib/core/time/damascus_clock.dart`.
- Modify: `app_ar.arb` with `error_<CODE>` for every error code in `apps/api/openapi.json` descriptions and in `packages/contracts`. Collect them with `grep -rhoE "[A-Z][A-Z_]{3,}" packages/contracts/src | sort -u`, then filter to the documented error codes.
- Modify: CI `mobile` job to add a drift check (run `tool/generate_api.sh`, then `git diff --exit-code packages/sunbula_api`).

**Interfaces:**
- `abstract interface class TokenStore { Future<AuthTokens?> read(); Future<void> write(AuthTokens t); Future<void> clear(); }`, backed by `flutter_secure_storage`.
- `AuthInterceptor`:
  - attaches `Authorization: Bearer`;
  - on 401 runs **one** in-flight refresh (`POST /auth/refresh`); concurrent 401s await the same `Future`;
  - **writes the new pair to `TokenStore` before** retrying;
  - if the refresh fails with 401, calls `onSessionExpired()`.
- `sealed class ApiFailure`: `NetworkFailure`, `ServerFailure(int status, String code, String message)` and `UnexpectedFailure`.
  - `bool get isPermanent` is true for 4xx except 408 and 429.
  - `ApiFailure.fromDioException(DioException)`.
- `class DamascusClock { DateTime nowUtc(); LocalDate today(); LocalDate dateOf(DateTime utc); }`. It uses the `timezone` package with `Asia/Damascus` (no DST since 2022, but use the tz database, not a fixed offset).

- [ ] **Step 1: Failing tests:**
  - `concurrent 401s trigger exactly one refresh`;
  - `new tokens are persisted before retry`;
  - `refresh 401 calls onSessionExpired and clears tokens`;
  - `maps {error:{code,message}} to ServerFailure`;
  - `408/429/5xx/network are not permanent`;
  - `DamascusClock.today at 2026-01-15T20:30Z is 2026-01-15 and at 21:30Z is 2026-01-16`, plus the same pair in July;
  - `every documented error code has an Arabic message` (reads the ARB and a checked-in list `test/fixtures/error_codes.txt`).
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** Generate the client and commit `packages/sunbula_api`.
- [ ] **Step 4: Run the mobile gate.** Expected: pass.
- [ ] **Step 5: Commit** `feat(mobile): api client, auth transport, Damascus time, error messages`.

### Task 5: Mushaf data in the app (no fonts yet)

**Files:**
- Create: `packages/quran-data/src/export-mobile.ts` and its test. It writes `dist/mushaf-pages-v1.json`:
  - pages, each with lines `{ line, type: 'ayah'|'surah_name'|'basmallah', centered, surah?, words: [[surah, ayah, wordIndex, glyph, text]] }`;
  - surahs `{ number, nameAr, ayahCount, startPage }`;
  - ayahs `{ surah, ayah, page }`.
  - Line type and centering come from `sources/qul/mushaf-layout-v1.db`, the same source as the existing build. Add a package script `export:mobile`.
- Create: `apps/mobile/assets/mushaf/mushaf-pages-v1.json` (copied by `tool/sync_mushaf.sh`, with a sha256 file checked in a test).
- Create: `lib/features/mushaf/domain/` (`MushafPage`, `MushafLine`, `MushafWord`, `WordRef`, `AyahRef`, `MushafRepository`), `lib/features/mushaf/data/asset_mushaf_repository.dart`.
- Create: `lib/features/mushaf/presentation/renderer/mushaf_page_renderer.dart` (interface only) and `renderer_config.dart` (`enum MushafRendererKind { glyphExact, fallback }`, read from `--dart-define=MUSHAF_RENDERER`, default `glyphExact`).

**Interfaces:**
- `abstract interface class MushafRepository { Future<MushafPage> page(int number); int pageOf(AyahRef a); List<AyahRef> ayahsOnPage(int page); Surah surah(int n); AyahRange rangeOfPages(int from, int to); }`.
- `abstract interface class MushafPageRenderer { Widget build(BuildContext c, MushafPage page, {required Map<WordRef, MistakeMark> marks, ValueChanged<WordRef>? onWordTap}); }`.

- [ ] **Step 1: Failing tests:**
  - quran-data: `export has 604 pages, 6236 ayahs, 77432 words, every page's lines in order, every ayah line non-empty`;
  - mobile: `asset sha256 matches`, `page 1 has 8 lines with a surah_name first`, `pageOf(2:1) == 2`, `pageOf(114:1) == 604`, `ayahsOnPage(582) starts at 78:1`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** The repository parses the JSON once in an isolate (`compute`) and keeps it in memory.
- [ ] **Step 4: Run** `pnpm --filter quran-data test` and the mobile gate. Expected: pass.
- [ ] **Step 5: Commit** `feat(mobile): bundled mushaf page data and renderer interface`.

### Task 6: Mockups for the remaining screens (controller with the owner; no code)

This is run by the controller with the owner, in the visual companion, using the approved system. No subagent.

- [ ] **Step 1:** Mock up these screens:
  - sign-in (phone and password);
  - invite redemption (phone, code, new password);
  - attendance step 1;
  - the recitation screens restyled (mushaf page with marks, mistake sheet, finish summary with grade and note);
  - the end-session summary;
  - the student record (progress map by surah and pages, recent recitations, a recitation on its page, attendance);
  - parent home (child list) and child home;
  - manager circle detail, add circle, add teacher, add student (with guardians), needs-attention list, transfer code (create and redeem);
  - the account screen (name, password, switch role, sign out, the "unsent records" block);
  - empty, loading, error and "couldn't send" states.
  Each set goes in a new `*.html` in the brainstorm `content/` folder.
- [ ] **Step 2:** The owner approves each set, or asks for changes. Record the approved file names in `apps/mobile/docs/screens.md`, one line per screen. Tasks 7–13 build only from those files.
- [ ] **Step 3: Commit** `docs(mobile): approved screen mockups index`.

### Task 6b: Backend: student gender and gendered notification text (owner, added 2026-11-09)

The owner chose boy/girl wording ("سمّع / غاب" for boys, "سمّعت / غابت" for girls). Runs right after Task 6, before Task 7.

**Files:**
- Modify: `apps/api/prisma/schema.prisma` (`Student.gender`, enum `StudentGender { MALE FEMALE }`, nullable) plus a migration; the students module (create, `PATCH /students/{id}`, presenters); `packages/contracts/src/students.ts`; `apps/api/src/modules/notifications/domain/notification-text.ts` and the directory that feeds it; e2e and unit specs; `openapi.json`; regenerate `apps/mobile/packages/sunbula_api`.

**Interfaces:**
- `studentSchema.gender`: `'MALE' | 'FEMALE' | null` (null only for students created before this task).
- `createStudentRequestSchema.gender`: required, `'MALE' | 'FEMALE'`. Idempotent replay compares it like the other fields.
- `PATCH /students/{id}` body becomes `{ fullName?, gender? }`, at least one present (VALIDATION_FAILED otherwise); same authorization as today's rename.
- Notification text (Eastern Arabic digits; "اليوم" when the session date is today in Asia/Damascus, otherwise "يوم <d MMMM>" in Arabic):
  - recitation, title = student's full name, body: MALE `سمّع {name} اليوم {from} إلى {to}، التقدير: {grade}`; FEMALE `سمّعت …`; null keeps today's neutral `تسميع جديد لـ {name}` title and `{from} إلى {to}، التقدير: {grade}` body.
  - absence, title = student's full name, body: MALE `غاب {name} اليوم عن {circleName}`; FEMALE `غابت …`; null `سُجّل غياب {name} عن {circleName}`.
  - `{from}`/`{to}` are `{surahName} {ayah}`; when both are in one surah, `{surahName} {fromAyah} إلى {toAyah}`.

- [ ] **Step 1: Failing tests:** `create requires gender`; `patch updates gender only`; `patch with empty body is 400`; `male recitation text`; `female recitation text`; `null gender keeps neutral text`; `same-surah range collapses`; `not-today uses the date`; `absence text by gender`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the backend gate**, regenerate openapi and the Dart client; the mobile gate still passes.
- [ ] **Step 5: Commit** `feat(api): student gender and gendered notification text`.

The app side (a required ولد / بنت choice on "add a student", an edit on the student page, gendered verbs in UI copy with the neutral fallback for null) belongs to Tasks 12 and 13.

### Task 7: Auth and role entry

**Files:**
- Create: `lib/features/auth/{domain,data,presentation}/`:
  - use cases `SignIn`, `RedeemInvite`, `RestoreSession`, `SignOut`;
  - `AuthRepository`;
  - `AuthBloc`;
  - screens `SignInScreen` and `RedeemInviteScreen`.
- Create: `lib/features/roles/`: the `RoleSet` domain mapping `GET /me`, `RoleChooserScreen`, `RoleShell` (per-role `MihrabTabBar`).
- Create: `lib/app/router.dart` (go_router with a redirect on auth state).

**Interfaces:**
- `enum AppRole { manager, teacher, guardian }`.
- `class RoleEntry { AppRole role; String scopeId; String title; String hint; }`, with one entry per mosque, circle or children group.
- **Routing (owner rule):** after sign-in or restore, more than one `RoleEntry` → `/choose-role`, exactly one → that role's home. This runs **on every app launch**.
- Tabs:
  - teacher: الطلاب, **الحلقة**, حسابي;
  - manager: الطلاب, **المسجد**, حسابي;
  - parent: per the Task 6 mockup.
- `SignOut` takes a `Future<int> Function() unsentCount` (wired to the Task 8 outbox). When the count is more than 0 it returns the sealed `SignOutResult.blocked(unsent: count)` (else `SignOutResult.signedOut()`) and never clears tokens.
- Phone input is normalized on the server. Send it as typed.

- [ ] **Step 1: Failing tests:**
  - blocs: `sign in success routes to chooser when 2 roles`, `single role skips chooser`, `chooser shown again on next launch`, `redeem with wrong code shows error_INVALID_INVITE`, `sign out with 3 unsent records is refused and tokens kept`;
  - a widget test of the chooser in RTL at scale 1.3.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement** from the Task 6 mockups and `role-chooser.html` option A.
- [ ] **Step 4: Run the mobile gate.** Expected: pass.
- [ ] **Step 5: Commit** `feat(mobile): sign-in, invite redemption and role chooser`.

### Task 7b: Backend: role summaries on GET /me (added 2026-11-09)

The approved role chooser (`role-chooser.html` option A) shows "٤ حلقات، ٥٢ طالبًا" on the manager card and "الجلسة القادمة: غدًا" on the teacher card. `GET /me` does not carry that data.

**Files:**
- Modify: the identity module's `GET /me` query and presenter, its read port and Prisma adapter; `packages/contracts/src/me.ts`; unit and e2e specs; `openapi.json`.

**Interfaces:**
- MANAGER role entry gains `activeCircleCount: number` and `activeStudentCount: number` (the mosque's ACTIVE circles; ACTIVE students currently in that mosque).
- TEACHER role entry gains `scheduleDays: number[]` (0=Sunday..6=Saturday, sorted, the circle's current schedule).
- One query per role kind, not one per entry (no N+1).

- [ ] **Step 1: Failing tests:** `me returns manager circle and student counts`; `counts ignore archived circles and inactive students`; `me returns teacher schedule days`; `me does not issue a query per role entry` (or an equivalent bounded-query assertion in the repository spec).
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the backend gate** and regenerate openapi.
- [ ] **Step 5: Commit** `feat(api): role summaries on GET /me`.

### Task 7c: Feedback system: loading, failure and snackbar (owner rule, added 2026-11-09)

Owner choices from `apps/mobile/docs/mockups/m-feedback.html`: **L3** for action loading and **F2** as the snackbar. The rules are in spec section 4.

**Files:**
- Create: `lib/core/design/feedback/`:
  - `ArchVeil`: the deep-green veil with the arch drawing itself in gold and a "جارٍ …" line. Use it as a wrapper or through `ArchVeil.run(context, future, label)`. It blocks input and back navigation while it runs.
  - `SunbulaSnackbar`: the F2 card that drops from the top over the header. It has a rose edge for failures and an emerald edge for success, one line of title and one of detail, and ✕. It auto-dismisses after 4 s, or stays while an optional action is shown. Only one shows at a time; a new one replaces the old. It respects the status bar and safe area.
  - `FieldError`: the rose border state on Sunbula inputs.
  - `FailureView`: the full failure for a screen, option A of `m-noconn.html`: centered, the gold arch with the no-signal sign, title, help line, "إعادة المحاولة", which runs ArchVeil. `StaleDataBanner` is option C: a compact rose-edged card with "تحديث" over cached content, plus the "آخر تحديث" line.
  - `Shimmer` and `ShimmerBlock` (owner): placeholder shapes with a slow, soft light, tinted gold, sweeping across them. Add ready-made `ShimmerRows` and `ShimmerLiftedCard` so each screen can build its own layout from them. Screen loading only; with reduced motion they are static.
- Create: `lib/core/validation/` (owner request, 2026-11-09). One `Validators` API that every form uses, pure Dart in the domain sense, with no Flutter imports outside a thin form adapter. Each rule returns a `ValidationFailure` enum (never a string). The presentation maps it to Arabic through the ARB file.
  - `required` (trimmed);
  - `phone`: the same rule as the server, `libphonenumber` with default region SY, through the `phone_numbers_parser` package. It accepts `09…`, `+963…`, `00963…`, spaces and dashes, and Eastern Arabic digits (normalized). The typed value is still sent as typed;
  - `password` (at least 8, at most 128);
  - `confirmMatches`;
  - `inviteCode` and `transferCode` (8 characters after removing spaces and dashes, letters and digits only, case-insensitive);
  - `personName` and `studentName`, and `circleName` (trimmed, 1–120);
  - `scheduleDays` (at least one day);
  - `compose(...)`, which returns the first failure.
  - Showing it: a client-side failure marks its own field (rose border, with the message under that field) when the user submits, and again on each later edit of that field. It never uses the snackbar; server failures use the snackbar.
  - Retrofit: sign-in, the invite steps and every later form use `Validators`. No inline ad-hoc checks.
- Modify: the Task 7 auth screens to use them (sign-in, invite steps, role chooser refresh, the حسابي sign-out block).
- Modify: `test/architecture_test.dart`. Features may not use `CircularProgressIndicator`, `LinearProgressIndicator`, `SnackBar`, `ScaffoldMessenger`, `showDialog` or `AlertDialog` directly.
- Modify: `lib/core/errors/`. Add one mapping from `ApiFailure` to a presentation `FailureKind { input, connection, server, sessionExpired }`:
  - an action failure goes to `SunbulaSnackbar` (input also marks the field);
  - a screen-load failure goes to `FailureView`.

**Interfaces:**
- Reduced motion (`MediaQuery.disableAnimations`): the arch appears drawn and still, and the snackbar appears without the drop.

- [ ] **Step 1: Failing tests:**
  - `sign-in shows the arch veil while waiting and blocks taps`;
  - `wrong password drops the rose snackbar and marks the field`;
  - `no internet on sign-in drops the snackbar`;
  - `snackbar auto-dismisses after 4 s and closes with ✕`;
  - `only one snackbar at a time`;
  - `success snackbar uses the emerald edge`;
  - `FailureView retry calls back`;
  - `reduced motion stops animations`;
  - `architecture: features use no stock spinner, snackbar or dialog`;
  - `shimmer is static with reduced motion`;
  - validators: `phone accepts 0944123456, +963944123456, 00963 944 123 456 and ٠٩٤٤١٢٣٤٥٦`; `phone rejects 0944`; `required rejects spaces`; `password rejects 7 characters`; `inviteCode accepts k7mq-2x9p`; `compose returns the first failure`; `sign-in with an empty phone marks the field, sends nothing`;
  - goldens (tagged `golden`) for each widget at 1.0 and 1.3.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the mobile gate** with `tool/check_goldens.sh`.
- [ ] **Step 5: Commit** `feat(mobile): Sunbula loading, failure and snackbar widgets`.

### Task 8: Local database, cache and sync engine

**Files:**
- Create: `lib/core/db/app_database.dart` and `tables/`:
  - `outbox_items(id TEXT PK, accountId, kind, payloadJson, createdAt, attempts, nextAttemptAt, lastErrorCode, state: pending|sending|failed)`;
  - cache tables `cached_students`, `cached_progress`, `cached_recitations`, `cached_sessions`, each with `accountId`, `fetchedAt` and JSON columns.
- Create: `lib/core/sync/outbox_item.dart` (freezed), `outbox_repository.dart`, `sync_engine.dart`, `connectivity_watcher.dart`.
- Create: `lib/features/class_session/data/prefetch_service.dart`.

**Interfaces:**
- `enum OutboxKind { attendance, recitation }`.
  - The payload for `attendance` is the Task 1 request for one circle and date.
  - For `recitation` it is the submit body, including `idempotencyKey`, `recordedAt` and `sessionDate`.
- `OutboxRepository`:
  - `Future<void> enqueue(OutboxKind kind, Map<String,Object?> payload)`;
  - `Stream<int> watchUnsentCount()`;
  - `Stream<List<OutboxItem>> watchFailed()`;
  - `Future<void> retryFailed(String id)`.
- `SyncEngine`:
  - `Future<void> drain()` processes items **in `createdAt` order**, one at a time, for the signed-in account only;
  - success → delete;
  - `ApiFailure.isPermanent` → `state=failed` and keep the item;
  - otherwise backoff of 5 s × 2^attempts capped at 15 min.
  - It triggers on connectivity regained, app resume, enqueue, and a 60 s timer while items are pending.
  - An item left in `sending` at startup goes back to `pending`. The server dedupes it by key.
- `PrefetchService.refresh()` loads, for each of the teacher's circles: its students, each student's progress, the last 5 recitations, and today's sheet. It runs on sign-in, resume and connectivity regained.

- [ ] **Step 1: Failing tests** (drift in memory, fake API):
  - `drains in order`;
  - `replays item after crash without duplicate` (an item in `sending` at startup is re-sent and the fake server answers 200 replay);
  - `permanent 400 RECORDED_AT_IN_FUTURE moves item to failed, not deleted`;
  - `network error backs off and retries`;
  - `expired access token refreshes then sends` (through the Task 4 interceptor);
  - `items of another account are not sent`;
  - `unsent count stream updates`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the mobile gate.** Expected: pass.
- [ ] **Step 5: Commit** `feat(mobile): offline cache and sync engine`.

### Task 9: Teacher class screen (attendance → recitation queue → end → summary)

**Files:**
- Create: `lib/features/class_session/{domain,data,presentation}/`:
  - `ClassSession` (domain: date, circle, roster, statuses, recited set);
  - `ClassSessionRepository` (reads from the cache, writes to the outbox);
  - `ClassSessionBloc`;
  - `AttendanceStepView`, `RecitationQueueView`, `NextStudentCard`, `EndSessionCard`, `SessionSummaryScreen`.

**Interfaces:**
- Owner rules:
  - two steps;
  - the next card is lifted above the queue;
  - sections "لم يسمّعوا بعد" and "سمّعوا اليوم";
  - `EndSessionCard` appears **as soon as the first student has recited**;
  - "end session" opens the summary: present, recited and absent counts, the names not recited and absent, pages today, sent state; buttons "تم" and "العودة إلى التسميع".
- Saving attendance enqueues one `attendance` item per save, with a fresh `clientRecordId` per changed record. `date` is `DamascusClock.today()` and `recordedAt` is `nowUtc()`.
- The queue order is attendance order (the roster's order). "Next" is the first present student who hasn't recited.
- `OfflinePill` in the header is bound to `watchUnsentCount` and connectivity.

- [ ] **Step 1: Failing tests:**
  - bloc: `only present students enter the queue`, `end card hidden until first recitation then shown`, `summary counts match`, `attendance change enqueues item with new clientRecordId`, `works with no network (fake connectivity offline)`;
  - widget: class screen at 320×690, scale 1.3, a 40-character name, no overflow.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement** from `premium-nav.html` B, `end-session.html` 2 and the Task 6 summary mockup.
- [ ] **Step 4: Run the mobile gate.** Expected: pass.
- [ ] **Step 5: Commit** `feat(mobile): teacher class screen offline`.

### Task 10: Mushaf renderers (needs the owner's font files)

**Prerequisite:** the owner supplies the QPC V1 per-page fonts (604 files) and the KFGQPC Uthmanic Script HAFS font. Place them under `apps/mobile/assets/mushaf/fonts/` and record their sources and licence in `apps/mobile/assets/mushaf/LICENSES.md`. If they haven't been supplied, the controller runs Tasks 11–13 first.

**Files:**
- Create: `lib/features/mushaf/presentation/renderer/glyph_exact_renderer.dart`, which loads the page's font on demand with `FontLoader('QCF_P%03d')` and caches the last 5.
- Create: `fallback_renderer.dart`, which draws word texts in Uthmanic HAFS on the same lines.
- Create: `mushaf_page_view.dart`: the frame, the surah name lines, basmallah, a page header with the surah and page number in Eastern Arabic digits, tappable words, mistake marks.

**Interfaces:**
- Marks: `MistakeMark { MistakeType type }`. Colors: `FORGOT` uses rose, `DIACRITICS` uses the amber `#9A6B12`, and the others are as approved in Task 6.
- `onWordTap(WordRef)`.
- Selected by `MushafRendererKind` (Task 5).

- [ ] **Step 1: Failing tests:**
  - `glyph renderer lays out 15 lines on page 50`;
  - `tapping a word reports its WordRef`;
  - `marked word shows its color`;
  - `fallback renderer shows the same words per line as glyph renderer for pages 1, 2, 582, 604`;
  - `renderer kind switch via dart-define`;
  - goldens of pages 1 and 582 in both renderers.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** Then compare the page-582 golden against the printed page and record it in `apps/mobile/docs/mushaf-check.md`. This is input for the hafiz review, not a sign-off.
- [ ] **Step 4: Run the mobile gate.** Expected: pass.
- [ ] **Step 5: Commit** `feat(mobile): glyph-exact and fallback mushaf renderers`.

### Task 11: Recitation recording

**Files:**
- Create: `lib/features/recitation/{domain,data,presentation}/`:
  - `RecitationDraft` (from, to, marks, grade, note);
  - `RecitationRepository` (enqueues to the outbox; reads the last recitation of a page from the cache);
  - `RecitationBloc`;
  - `RecitationScreen`, `MistakeSheet`, `RecitationSummarySheet`.

**Interfaces:**
- The flow is exactly platform spec section 7. The teacher picks the starting page (search by surah or page number; the app never suggests one, owner rule), taps words, uses "الصفحة التالية" and "إنهاء التسميع", then gets the summary with one grade (ممتاز / جيد جداً / جيد / يُعاد), an optional note (≤ 1000 characters) and "حفظ وإرسال للأهل".
- Mistake types: نسيان, تشكيل, لفظ, تردّد, تجويد, تلقين, plus "إلغاء التعليم". One mark per word.
- `from` is the first ayah of the start page and `to` is the last ayah on the last page shown.
  - The teacher may change `from` and `to` to the exact ayah in the summary, as in the backend contract.
  - A mistake outside the range is removed with a visible notice.
- On save, it enqueues `recitation` with a fresh `idempotencyKey`, `recordedAt = nowUtc()` and `sessionDate = today`.
- When a page opens, the marks from that student's last recitation of the same page are shown faintly, toggled by a header control.

- **Owner decisions (2026-11-10)** for what the mockups do not show:
  - Start page: a bottom sheet with one search field (surah name or page number) over the 114 surahs with their start pages.
  - Range in the summary: tapping the range opens a sheet with from and to rows, each a surah and a stepped ayah; mistakes left outside are removed with a notice of how many.
  - Last time's mistakes: a chip "الأخطاء السابقة" in the header's counts row shows or hides them; it appears only when the page has some. The mockup's legend line stays under the page.
  - Leaving (✕ or back) with marks or extra pages asks "تجاهل هذا التسميع؟" first; with nothing recorded it just closes.
- [ ] **Step 1: Failing tests:**
  - `two marks on one word keeps the last`;
  - `remove mark`;
  - `range computed from pages 582–583`;
  - `editing range drops out-of-range mistakes with notice`;
  - `save enqueues one item with idempotencyKey`;
  - `REPEAT grade allowed`;
  - `note over 1000 chars blocked`;
  - `previous mistakes for same page shown when cached`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement** from the Task 6 restyled mockups. The renderer comes from Task 10. Until Task 10 lands, tests use a fake `MushafPageRenderer`.
- [ ] **Step 4: Run the mobile gate.** Expected: pass.
- [ ] **Step 5: Commit** `feat(mobile): recitation recording on the mushaf page`.

### Task 12: Student record, parent area, notifications

**Files:**
- Create: `lib/features/student_record/`: `StudentRecordScreen` (progress by surah and pages, recent recitations, a recitation detail on its page with marks, attendance), shared by all three roles.
- Create: `lib/features/parent/`: the children list and child home (today's recitation first, per platform spec section 9), view only.
- Create: `lib/features/notifications/`: `firebase_messaging` setup, `POST /me/devices` on sign-in and token refresh, `DELETE /me/devices/{token}` on sign-out, and deep links from push payloads to the related screen.
- Modify: Android and iOS Firebase config through `flutterfire configure --project=sunbula-63 --platforms=android,ios`. Commit `firebase_options.dart`; `google-services.json` and `GoogleService-Info.plist` are committed too because they are not secrets.

**Interfaces:**
- Push payloads match the backend outbox (`RECITATION_RECORDED`, `ABSENCE_RECORDED`, carrying `studentId` and `recitationId` or `date`). The route is `/student/{id}/recitation/{rid}` or `/student/{id}/attendance`.
- The history-scope view (`view: 'history'`) shows only name and status.
- For the teacher, `StudentRecordScreen` reads the Task 8 cache when offline and shows `fetchedAt` ("آخر تحديث").

- [ ] **Step 1: Failing tests:**
  - `parent with 2 children sees chooser list`;
  - `child home shows today's recitation first`;
  - `history view hides progress and guardians`;
  - `push RECITATION_RECORDED opens recitation detail`;
  - `device token registered once per token`;
  - `sign-out deletes token`;
  - `progress shows paper-history portions labeled من الورق`;
  - `teacher offline sees cached record with last-updated time`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement** from the Task 6 mockups.
- [ ] **Step 4: Run the mobile gate** and `flutter build ios --no-codesign --simulator`. Expected: pass.
- [ ] **Step 5: Commit** `feat(mobile): student record, parent area and push notifications`.

### Task 13: Manager area and account screen

**Files:**
- Create: `lib/features/manager/`:
  - `ManagerHomeScreen` (circles first: teacher, student count, this month's attendance, a needs-follow-up line);
  - `CircleDetailScreen`;
  - add circle, teacher and student forms (student with 1–4 guardians `{phone, name}`; replays shown per the `replayed` contract);
  - change teacher;
  - `NeedsAttentionScreen`;
  - the students tab;
  - transfer code create and redeem;
  - a WhatsApp share of invites through `url_launcher` with the server's `whatsappUrl`.
- Create: `lib/features/account/`: name (`PATCH /me`), change password, switch role (back to `/choose-role`), sign out with the Task 7 unsent block and a "send now" action that calls `SyncEngine.drain()`.
- Manager class recording reuses Task 9 and Task 11 screens, with the circle chosen from the circle detail.

**Interfaces:**
- From the backend: `GET /mosques/{id}/overview` and `/attention`, `POST /mosques/{id}/circles`, `PUT /circles/{id}/teacher`, `POST /circles/{id}/students` (with `idempotencyKey`), `POST /students/{id}/transfer-codes`, and `POST /mosques/{id}/transfers`.
- `inviteWithheld: true` shows the "has an account already" message, never a code.

- [ ] **Step 1: Failing tests:**
  - `home lists circles with attendance`;
  - `add student with duplicate guardian phone blocked client-side`;
  - `create student retry uses same idempotencyKey`;
  - `invite opens wa.me url`;
  - `inviteWithheld shows message`;
  - `transfer code shown once with expiry`;
  - `sign out blocked with unsent records then send now drains and allows`;
  - `switch role returns to chooser`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement** from `manager-home.html` C and the Task 6 mockups.
- [ ] **Step 4: Run the mobile gate.** Expected: pass.
- [ ] **Step 5: Commit** `feat(mobile): manager area and account screen`.

### Task 14: End-to-end journey, release docs

**Files:**
- Create: `apps/mobile/integration_test/offline_class_test.dart`. It runs against the local compose stack (`docker compose --profile app up`) with a seeded admin, through real HTTP.
- Create: `apps/mobile/docs/ios-release.md` (APNs key → Firebase, signing, TestFlight, App Store listing) and `apps/mobile/README.md` (setup, `--dart-define`s, regenerating the API, running tests, the font prerequisite).
- Modify: CI `mobile` job (unchanged gate; the integration test runs locally only, documented in the README).

- [ ] **Step 1: Write the journey.**
  1. Sign in as a teacher with two roles: the chooser appears.
  2. Go offline: attendance for 3 students (1 absent), then a recitation for 78:1–78:40 with one `FORGOT`.
  3. The unsent count is 2, and sign-out is refused.
  4. Go online: drain, and the unsent count is 0.
  5. Sign in as the guardian: the recitation is visible with its mistake.
  6. The server outbox has one `RECITATION_RECORDED` and one `ABSENCE_RECORDED`.
- [ ] **Step 2: Run** `flutter test integration_test -d <emulator>`. Fix any gaps; each fix gets its own unit test in the owning feature.
- [ ] **Step 3: Run the full backend gate and the mobile gate.** Expected: pass.
- [ ] **Step 4: Commit** `test(mobile): offline class end-to-end journey and release docs`.
