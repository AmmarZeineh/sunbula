# Sunbula mobile app: design

Plan 2 of 3. It builds on the platform design (`docs/superpowers/specs/2026-11-04-sunbula-design.md`, the "platform spec") and on the finished backend (`apps/api`, merged to `main`). The platform spec already fixes roles, the invite chain, mosque → circle → student, attendance, the recitation flow and the mushaf source rules. This document adds what the mobile app needs on top. Where they disagree, this document wins.

Decisions are marked **(owner)** when the owner made them in brainstorming. They are marked **(designer's call)** where the owner handed the choice over.

## 1. Intent and why

Teachers record attendance and recitations in class, on the mushaf page, instead of on paper. Parents finally see what their child recited. The app replaces the paper sheet, so it has to work in a mosque with **no internet (owner)**, and it has to feel like a premium product. The owner's bar is "a $5k app, not just any UI".

## 2. Goals, non-goals, anti-goals

**Goals**
- One Flutter app for Android and iOS, used by mosque managers, teachers and parents.
- A full teacher class workflow with no network, synced automatically later.
- A premium, distinctive visual identity applied consistently to every screen (section 4).

**Non-goals for v1**
- English UI. Only Arabic ships, but localization is wired from day one (section 9).
- Manager notes or announcements to parents. **(owner: "we will add it later")**
- Parent actions of any kind. Parents only view **(owner)**.
- The platform admin role. The admin uses the web dashboard (Plan 3).
- iOS release. iOS must build and run, but shipping waits for the owner's Apple Developer account **(owner)**.

**Anti-goals (failure even if everything works)**
- Any error in the displayed Quran text (from the platform spec, still binding).
- Losing a class recorded offline.
- A generic, template-looking UI.
- The app telling the teacher what the student should recite next. The student says what they prepared, and the teacher opens that page **(owner)**.

## 3. Platforms and release

- Android and iOS from one codebase, with no Android-only plugins or APIs. Android ships first.
- Firebase project `sunbula-63`. Register both an Android app and an iOS app in it (`flutterfire configure`).
- **iOS release checklist (for the day the Apple account exists):** APNs key uploaded to Firebase Cloud Messaging, signing, TestFlight, App Store listing. Keep the checklist in the repo (e.g. `apps/mobile/docs/ios-release.md`).
- The iOS project must keep building and running in the simulator throughout development.

## 4. Visual identity (owner rule: the whole app matches this)

Reference mockups, all in `.superpowers/brainstorm/35635-1794141317/content/`:
- `premium-nav.html`, option B: the class screen with the mihrab tab bar. **(owner)**
- `end-session.html`, option 2: the end-session card. **(owner)**
- `role-chooser.html`, option A: the role chooser. **(owner)**
- `manager-home.html`, option C: the manager's circles-first home. **(owner)**

The recitation-on-the-mushaf screens from the platform spec (`.superpowers/brainstorm/29537-1793752003/content/recitation-flow-v3.html`) keep their flow but must be restyled into this system.

Tokens:
- **Colors:**
  - deep mosque green `#0B3B2E`, for headers and primary surfaces;
  - emerald `#136B4C`, for actions;
  - leaf tint `#E2EEE7`;
  - cool ivory ground `#F5F7F2`, not cream;
  - illumination gold `#C29A4B` and pale gold `#EADBB8`;
  - ink `#10231B`, muted `#5F6F67` and rule `#DCE4DF`;
  - rose `#B23A36`, for absence and alerts.
  - Mistake colors keep the platform spec's logic: red for forgetting, amber for diacritics, and the other types within the same family.
- **Type:** Reem Kufi for headings and display numbers, Readex Pro for body and UI text. Quran text uses the QPC per-page glyph fonts (platform spec section 8), never a UI font.
- **Signature header:** a deep-green band with an arched lower edge (an elliptical clip) and a faint gold geometric pattern of 8-point stars at about 13% opacity. It holds the screen title, a subtitle line and the screen's context controls. This is the app's one bold element; everything below it stays calm.
- **Mihrab tab bar:** a white bar with three destinations. The center one is raised as an arch-shaped "bubble" in deep green with a gold icon, ringed in white and pale gold. Per role:
  - teacher: الطلاب, **الحلقة**, حسابي;
  - manager: الطلاب, **المسجد**, حسابي;
  - parent: the builder chooses equivalent destinations in the same pattern, for example أبنائي as the center.
- **Lifted card:** the most important item on a screen overlaps the header's lower edge as a raised white card. On the class screen this is the next student.
- **Lists:** rows are separated by rules inside quiet sections, not as identical floating cards. Avatars are monograms in rounded squares.
- **Offline status:** a gold-outlined pill in the header saying the work is saved on the phone. It appears whenever the device is offline or has unsent records.
- **Quality floor:** right-to-left everywhere, Eastern Arabic numerals in UI copy, accessible contrast, large tap targets for use in class, and the system text-scale setting respected.
- **Loading and failure (owner rule, 2026-11-09): every loading state and every failure uses the Sunbula feedback widgets, never a stock spinner, `SnackBar` or dialog.** The options are in `apps/mobile/docs/mockups/m-feedback.html`.
  - **Action loading: L3 (owner).** After the user presses an action button (for example "دخول", or saving a recitation), the screen gets the deep-green veil with the app's arch drawing itself in gold and the action's "جارٍ …" line. The pressed button is disabled.
  - **Screen loading (owner):** a screen that is fetching its data shows shimmer placeholders in the shape of its real layout: the header stays real, and rows, cards and the lifted card are placeholders with a slow, soft light sweeping across them, tinted toward gold to match the brand. Shimmer is for loading a screen only. Actions such as signing in, redeeming an invite or saving use the L3 veil. A screen that already has saved data shows that data, not shimmer.
  - **Snackbar: F2 (owner).** A white card with a rose edge drops from the top over the header. It says what happened in one line, leaves by itself after a few seconds, and can be closed with ✕. It is used for the result of an action, including wrong input such as a wrong password or code, where the field at fault also gets a rose border. A success variant uses the same card with an emerald edge, for example "حُفظ".
  - **Screen failure (owner):** a screen whose data could not load, for example for lack of internet, shows a full failure widget with what happened and "إعادة المحاولة", never only a snackbar. Its look is option A in `apps/mobile/docs/mockups/m-noconn.html` **(owner)**: centered in the page, with the gold arch and a no-signal sign, a title, one help line and "إعادة المحاولة", which runs the L3 veil while it retries. When the phone already has data for the screen, that data stays visible: a compact card with a rose edge ("لا يوجد اتصال بالإنترنت", "تعرض آخر بيانات محفوظة", "تحديث") sits under the header, and "آخر تحديث: …" shows below the content (option C).
  - Reduced motion is respected: animations stop and the state is still clear.
- **Process rule:** every screen not shown in the reference mockups gets an HTML mockup in this system, which the owner approves before implementation (section 12).

## 5. App entry and roles

- **Sign-in:** the invite-code redemption and phone/password login from the platform spec and the backend (`/auth/*`). Tokens are kept in secure storage.
- **Refresh:** must be single-flight, and the new token pair is saved before it is used. This is required by the backend's strict refresh-token reuse detection (ledger ruling, Task 7).
- **Role chooser (owner):** a person with more than one role chooses every time the app opens, from large cards, one per role. Each card shows the role, the mosque or circle, and a one-line hint. Someone with a single role skips the chooser and lands directly on their home **(owner)**.
- **Switching roles:** returning to the chooser without restarting the app is the builder's call, for example from حسابي.
- Roles come from `GET /me`.

## 6. Teacher

### Class screen (owner: two steps)
1. **Attendance:** the day's session with the circle's students. The teacher marks each one. The platform spec states are present and absent, and the backend also supports late and excused.
2. **Recitation queue:** only the students who are present.
   - A **"next" card** lifted above the list shows the next student, their last recitation, and a "start recitation" button.
   - Below it, a **"not recited yet"** section and a **"recited today"** section (owner), showing each recited student's portion and grade.
   - The header shows both steps with counts, for example "9 present" and "3 of 9".
- **End session (owner):** a card rises above the tab bar **as soon as the first student has recited**. It says how many are left and has an "end session" button. Ending opens a **summary** **(owner)**:
  - present, recited and absent counts;
  - who didn't recite and who was absent;
  - pages recited today;
  - whether the data has been sent.
  - It offers "done" and "back to recitation".
  - **Ending really ends the session (owner, 2026-11-13; replaces "ending locks nothing"):**
    - Pressing "done" on the summary marks today's session of that circle as **ended**. "Back to recitation", or leaving the summary any other way, does not.
    - While ended, attendance and recitation are **read-only**: the attendance controls and "all present" are off (each student's status still shows), no recitation can be started, and the two step tabs still switch. The bloc refuses the writes as well as the screen.
    - The card above the tab bar then says the session has ended and offers **view summary** (which only closes) and **reopen session**, which asks for confirmation in a bottom sheet. Reopening makes everything editable again, and the session can be ended again.
    - "Ended" is kept **on the phone only**, per signed-in account, circle and class date (Damascus): it survives leaving the screen and restarting the app, is gone the next day, and is removed with the account's data at sign-out. The server has no such notion and nothing is queued for it; the 24-hour correction rule on the server is unchanged.
  - **Attendance guard (owner, 2026-11-13):** while the session is open, attendance can be changed freely, except that a student who has already recited today cannot be marked absent or excused (late is still allowed); tapping either explains why.
- **Recitation:** exactly the platform spec section 7 flow:
  - the mushaf page, with a word tap opening the mistake types;
  - next page;
  - finish, then the summary with one overall grade and an optional note;
  - "save and send to parents".
  - The teacher opens the page the student says they prepared. The app never suggests it **(owner)**. A recitation can be one page, several pages, or a whole surah.
- **Progress:** progress updates only through recitations with a passing grade, plus the existing "mark from paper" by juz or surah **(owner, confirmed)**. There is no other manual marking.

### Visible offline (owner)
For every student in the teacher's circles, the app shows offline:
- how much they have memorized and which parts (pages and surahs);
- their last few recitations, with date, portion and grade;
- the mistakes from the last recitation of the **same page**, shown when that page is opened again.

The data is fetched whenever the device has internet, for example at home, and is ready for class.

## 7. Manager

- **Home, circles first (owner):** the mosque's circles, each with its teacher, student count and this month's attendance. There is also one "needs follow-up" line, which opens the needs-attention list from the backend dashboard.
- **Tapping a circle:** its students, add a student, change the teacher.
- **The "+" in the header:** add a circle, a teacher or a student.
- **Students tab:** every student in the mosque.
- **Any student's record:** the same view parents see (platform spec section 10).
- **Recording:** the manager can record attendance and recitations for any circle (platform spec), with the same class screen.
- **Transfer codes:** only the manager creates them **(owner)** (section 10).
- They open the app any time, mostly on circle days, to add people or to look at students **(owner)**.

## 8. Parent

- View only **(owner)**: today's recitation with the grade and the teacher's note, the mushaf page with the mistakes marked, attendance, and progress (platform spec section 9).
- **Several children:** they choose a child first. Accepted at playback.
- **Push notifications:** recitation recorded, and absence recorded. Each one opens the related screen.

## 9. Offline and sync (owner rules)

- Everything in the class workflow works with no network:
  - attendance;
  - recitations, with mistakes, grade and note;
  - opening extra sessions, if the builder keeps that feature.
- Records are saved on the phone and sent automatically when the network returns, with no user action.
- **Late arrival:** a record is accepted as normal however late it arrives, even days later.
- **Conflicts:**
  - When the teacher's offline record for a student and day differs from what the manager entered online, **the teacher's record wins**.
  - A correction the manager makes **after** the teacher's record has arrived is a deliberate later edit, and it stands. **(owner, accepting the suggestion)**
  - If the teacher and the manager both record a **recitation** for the same student and day, both are kept as separate recitations. **(owner, accepting the suggestion)**
  - When the manager records a class, the records go through the same offline queue.
- **Unsent records and sign-out (owner, accepting the suggestion):** signing out is refused while records are unsent. The app explains why and offers to send them first. The queue therefore always belongs to the signed-in account. A lost or broken phone loses its unsent records, which is accepted.
- **Teacher changed:** if the teacher was moved or removed after class but before syncing, the class they recorded is still accepted.
- **Student changed:** if the student moved circle or was deactivated after class but before syncing, the record is still accepted, on the principle "what was true in class counts". Accepted at playback.
- **Parents:** notifications go out when the record reaches the server.
- **24-hour window:** the correction window counts from when the record was made in class, so the client sends its recorded-at time.
- Idempotency uses the backend's existing idempotency keys. Each queued record keeps its key across retries.

### Mushaf rendering (owner, accepting the suggestion)
Build both renderers behind one interface:
- **Glyph-exact (default):** the QPC V1 per-page fonts on the QUL layout.
- **Fallback:** the KFGQPC Uthmanic Hafs font on the same page and line layout.

A build-time setting picks between them. If KFGQPC refuses glyph permission, release goes ahead on the fallback. Release still requires the hafiz sign-off (`packages/quran-data/HAFIZ-REVIEW.md`).

## 10. Backend changes required

These go into Plan 2 as backend tasks before the matching app features:
1. **Late offline sync:** accept sessions, attendance and recitations dated any time in the past when they come from the offline queue. Today the backend refuses sessions more than 7 days back. Accept a client-supplied recorded-at time, bounded so it is not in the future.
2. **Teacher wins conflicts:** an offline attendance record from the circle's teacher replaces a manager's entry for the same student and day. Revisions are kept.
3. **Validity at record time:** accept offline records when the teacher's role and the student's placement were valid at the recorded-at time, even if they changed before the record arrived.
4. **Transfer codes:** remove the parent's ability to create transfer codes. Only the manager of the student's current mosque creates them. For a deactivated mosque, the platform admin creates them, through an admin endpoint the web dashboard (Plan 3) will use.
5. **Offline identity (designer's call):**
   - Offline writes address the session by **circle and date**, never by a server id. Attendance goes to a date-keyed endpoint that opens the session if needed. A recitation may name its session by date.
   - Opening a session is already idempotent per circle and date, so a class recorded offline on two phones merges into one session, and the app never has to remap ids.
   - Every queued write carries a client-generated UUID: the idempotency key for a recitation, a client record id for each attendance record. The server treats a repeat as the same write, so a retry, even after a manager's later correction, never re-applies an old record.
6. **Student gender (owner, 2026-11-09):** each student is a boy or a girl, chosen when the student is added and editable later, so the app and the notifications say "سمّع / غاب" or "سمّعت / غابت". Students added before this have no gender and get neutral wording.
7. Regenerate `openapi.json` and the Dart client after each change.

## 11. How it is built

- **Flutter**, Clean Architecture in every feature: domain, data and presentation layers, with dependencies pointing inward. Senior-level code (owner standard).
- **Owner's choices:**
  - bloc for state;
  - Flutter localization (gen-l10n, ARB files) with Arabic only for now;
  - get_it for dependency injection;
  - freezed;
  - json_serializable where needed;
  - dio for networking.
- **Designer's calls:**
  - drift (SQLite) for offline data and the outbound sync queue;
  - the API client generated from `apps/api/openapi.json` (dio-based) and wrapped behind repository interfaces;
  - secure storage for tokens;
  - firebase_messaging for push.
- **Location:** `apps/mobile` in the same monorepo. Flutter keeps its own tooling and is not part of the pnpm workspace.
- **CI:** add a mobile job to `.github/workflows/ci.yml`, path-filtered, running analyze, tests and an Android build. It must feed the existing `ci-ok` gate.
- **Tests:** unit tests for domain logic and blocs, widget tests for key screens, and integration tests for the offline-then-sync path.

## 12. Left to the builder

- The parent's tab bar destinations and home layout, the student-record screen, the sign-in and invite screens, the settings and account screen, and the empty, error and loading states. Each one gets an HTML mockup in the section 4 system, approved by the owner before it is built.
- Mushaf storage, fonts and caching in the app, within the platform spec rules.
- How much data is pre-fetched for offline use, and how often.
- Thresholds and copy, in Arabic, plain and direct.
