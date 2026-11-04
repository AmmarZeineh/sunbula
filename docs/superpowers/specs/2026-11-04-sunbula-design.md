# Sunbula: Design Document

Date: 2026-11-04
Status: Draft, awaiting the project owner's approval

> Reading note: anything marked **(designer's call)** is a choice I proposed rather than something the project owner asked for. They accepted it when reviewing summaries, but it deserves a second look. Everything else came from the project owner.
>
> Product UI language is Arabic (RTL). Arabic terms below are the exact labels the UI should use.

---

## 1. Intent and why

Sunbula is a platform for mosques. Every mosque registered on it runs its Quran memorization circles (halaqas) through it.

**The problem today:** memorization tracking in mosques is on paper. Each student has a sheet with boxes; the teacher ticks the surahs the student has memorized and writes notes about mistakes. Parents mostly have no idea what is happening with their child.

**Success:** mosques rely on Sunbula instead of paper, completely.

**It's a tracking tool:** the owner clarified that recording speed is not the goal; accurate tracking of each student is.

## 2. Goals, non-goals, anti-goals

### Goals
- The teacher records each student's recitation on the actual mushaf page, marking the words the student got wrong and the type of mistake.
- Parents know "what did my child recite today" and how it went, and they see attendance.
- The mosque manager knows how the mosque's circles are doing and where to step in.
- The platform admin manages mosques on the platform.
- Historical records are never lost.

### Non-goals for v1
- **Revision (muraja'a):** only new memorization is recited and recorded; no revision tracking.
- PDF reports or Excel export **(designer's call)**.
- More than one riwaya or mushaf edition.
- SMS or SMS-based OTP (not practical in Syria right now).
- App distribution and how the app reaches users in Syria: the owner handles this; out of scope.

### Anti-goals (failure even if everything else works)
- **Any error in the Quran text**: letters, diacritics, or page layout. This is the most important requirement in the project.
- Losing any historical record (recitation or attendance) because circles, schedules, or students changed.

## 3. Constraints and technical decisions

| Part | Technology | Decided by |
|------|-----------|-----------|
| Mobile app | Flutter | Owner |
| Admin dashboard (web) | React | Owner |
| Backend | NestJS (TypeScript) | Owner, on the designer's recommendation |
| Database | PostgreSQL | **Designer's call**: highly relational data |
| Push notifications | Firebase Cloud Messaging | Owner |

- **A single developer** will maintain all the code. This is the main reason for one mobile app and one language (TypeScript) across web and backend. Shared types between React and NestJS are encouraged.
- **One Flutter app for all mobile roles** (manager, teacher, parent). After login, each user lands on the screens for their role. Agreed.
- **The whole UI is Arabic and right-to-left** **(designer's call)**.
- The owner confirmed Firebase works in Syria; no need to plan around it.

### Engineering standards (owner's requirement)
- Senior-level, clean code on every side: Flutter, React, and NestJS.
- Clean Architecture on all three: domain logic independent of frameworks, UI, and database; clear layers (domain, application/use cases, infrastructure, presentation) with dependencies pointing inward.
- Always check for bugs: tests on domain logic and use cases, code review before each piece is considered done.
- **Language split:** the app UI is Arabic (RTL) with a well-chosen Arabic font. All code, identifiers, comments, commit messages, and Markdown documents are in English.

## 4. Roles and accounts

### Roles
- **Platform admin** (web): adds mosques, deactivates them, assigns each mosque its manager.
- **Mosque manager** (mobile): **exactly one manager per mosque**. Manages the circles, teachers, and students in the mosque.
- **Circle teacher** (mobile): records recitation and attendance for the students in their circle.
- **Parent / guardian** (mobile): follows their children.

### Identity: one person, one account, multiple roles
- **The phone number identifies the person.** If the same number is added as a teacher and as a parent, or as a manager and a teacher, it is one account with multiple roles.
- The owner confirmed this happens in practice (a manager who teaches a circle; a teacher whose child is a student in another circle).
- The app offers an easy way to switch between roles.
- A parent sees all their children in one account, even across different mosques.
- **(Designer's call)** Students have no account of their own; a student is a record linked to their guardians' phone numbers.
- **A student can have several guardian numbers** (e.g. mother and father). Each guardian gets their own invite and receives the notifications.

### Invite chain (no SMS)
Every account is created by the level above it:
1. **Admin** adds the mosque and the manager's number → an invite code for the manager.
2. **Manager** adds a teacher by number → an invite code for the teacher.
3. **Teacher** (own circle only) or **manager** (any circle in the mosque) adds a student with the parent's number → an invite code for the parent.

**Sending:** a "Send on WhatsApp" button opens WhatsApp on the sender's phone with a prefilled message containing the code (or a link) and how to install the app. The sender just taps send. No WhatsApp API integration and no messaging cost (a `wa.me`-style link or similar; details to the builder).

**First login:** the person enters their number and the code, chooses a password once, and stays logged in after that.

**Lost access:** the manager (or the admin, for a manager) issues a new code. **(Designer's call)** issuing a new code invalidates the old one, and every code expires; exact expiry to the builder.

**If the number already has an account** (e.g. a teacher added as a parent): **(designer's call)** no new code is needed; the new role simply appears on their account.

## 5. Structure: mosque → circle → student

- **Mosque:** name, one manager, status (active / deactivated).
- **Circle:** belongs to a mosque; has a name, one teacher, and a weekly schedule of days.
- **Student:** belongs to exactly one circle at a time; linked to a parent's phone number.

### Manager permissions
- Create circles, name them, assign a teacher.
- Set each circle's days.
- Add students to any circle in the mosque; move students between circles.
- Add teachers and send them invites.
- Reissue invite codes.

### Teacher permissions
- Add new students to their own circle only.
- Record attendance and recitation for their circle's students.
- Send invite codes to their students' parents.

### History is never lost
- If the schedule changes, a student moves, a circle's teacher changes, or a circle or mosque is deactivated: all past sessions and recitations stay saved and linked to the student.
- Every recitation and attendance record stores who recorded it and which circle the student was in at the time.
- **(Designer's call)** no hard deletes of any record; only deactivate or archive.

### Moving between mosques
- A student is one record across the platform, not per mosque. Moving to another mosque is a transfer of that same record.
- After the transfer, the new mosque's manager and teacher see the student's full history, including records from the old mosque.
- **(Designer's call)** The old mosque keeps read access to the records it created, but no longer sees anything new.

## 6. Schedule and attendance

- The manager sets each circle's weekly days.
- On a circle day, the teacher finds today's session ready with their students listed.
- Attendance states: present, absent. **(Designer's call)** plus: late, excused absence.
- **(Designer's call)** the teacher can open an extra session on a day outside the schedule.
- Parents see attendance and get a notification on absence.

## 7. Recitation: the heart of the app

### The mushaf
- **Madani mushaf, 604 pages, Hafs riwaya** (owner confirmed Hafs; choosing the Madani edition is a **designer's call** because it is the most widespread edition for that riwaya).
- The page on screen must match the printed page: same lines, same page start and end.
- The smallest unit of a recitation is one page; a session may cover a surah or more than one surah.

### The flow (agreed in the mockups)
1. **Student is reciting:** the teacher sees the mushaf page. The page is clean; words with a mistake are colored by mistake type. At the bottom: "الصفحة التالية" (next page) and "إنهاء التسميع" (finish recitation).
2. **Tap a word:** a small sheet appears with mistake types only, no grading:
   نسيان (forgot), تشكيل (diacritics), لفظ (pronunciation), تردّد (hesitation), تجويد (tajweed), تلقين (needed prompting). Plus "إلغاء التعليم" (remove mark).
3. **End of recitation:** a summary: from where to where (surah and ayah), number of pages, number of mistakes by type. The teacher gives **one overall grade** for the whole session (ممتاز excellent, جيد جداً very good, جيد good, يُعاد repeat) and an optional note for the parents, then "حفظ وإرسال للأهل" (save and send to parents).

- **No per-ayah grading.** One grade at the end of the recitation.
- **(Designer's call)** A recitation is stored as an ayah range (from surah:ayah to surah:ayah). The screen still works page by page; storing ayah ranges lets progress be shown both by page and by surah, even when a short surah ends mid-page.
- **(Designer's call)** A recitation graded "يُعاد" does not count as memorized. The retry is a new record; both stay in history. Progress counts any passing recitation of a portion.
- **(Designer's call)** Corrections: a teacher can edit their own records for 24 hours; the manager can edit any record in the mosque at any time. Every change is logged (who, when, before/after). Parents see the corrected version without a second notification.
- **(Designer's call)** The manager can record recitation and attendance for any circle in the mosque (covers an absent teacher).

### Existing memorization (from paper)
- The teacher or manager can enter a student's starting point from their paper sheet (e.g. "has memorized Juz 30 and 29").
- These portions are marked "from paper", distinct from recitations recorded in the app, and count toward progress.
- **(Designer's call)** Entry granularity: by juz or by surah.
- Reference mockup for these screens: `.superpowers/brainstorm/29537-1793752003/content/recitation-flow-v3.html`.

### Visual identity (agreed in the mockups)
- Primary color: dark mosque-dome green (`#0E5C3F`, darker `#0A3D2B`).
- Gold from mushaf ornamentation (`#B48A3A`), only for the page frame and ayah numbers.
- Mistake colors: red for forgetting, amber for diacritics; the remaining types are the builder's call within the same logic.
- Fonts: a mushaf font for Quran text (the mockup used Amiri Quran as a stand-in; in the app, prefer the King Fahd Complex fonts if available, see section 8), and Readex Pro for UI.
- The owner rejected the first plain design and asked for a premium look. Visual quality matters.

## 8. Quran text source (hard requirement)

- Text, glyphs, and page/line layout come from the **Madani mushaf (King Fahd Complex)** via well-known, verified digital sources such as **Tanzil** and **QUL (Quranic Universal Library)** from Quran.com. These provide word-by-word text mapped to page and line **(designer's call)**.
- The text is bundled in the app and backend, read-only. **Nobody can edit it, not even the admin.**
- Every mistake is stored as a stable reference to the word (surah, ayah, word index), not as the word's text, so it stays correct forever.
- **Verification before adoption (designer's call):**
  - Automated comparison of the text between two independent sources.
  - Check page count (604), ayah count (6236), and the start and end of every page.
  - Manual review of a sample of pages against a printed mushaf.
- The builder must confirm and document the license for the data and fonts.
- **Rendering (owner: "best for the app"; approach is the designer's call):** match the printed page glyph for glyph using the King Fahd Complex per-page mushaf fonts (as distributed via QUL), with word-level positions so each word stays tappable. Fallback only if those fonts can't be licensed: the same page and line layout rendered with the King Fahd Complex Uthmanic Hafs font.
- **Final sign-off (designer's call):** before launch, a qualified hafiz reviews sample pages against a printed mushaf and approves. The owner arranges this reviewer; it is a blocking release milestone.

## 9. What parents see

- First: **what their child recited today**, with the overall grade and the teacher's note.
- The mushaf page itself with the mistakes marked on it.
- Attendance and absences.
- How much of the whole Quran the child has memorized, like the paper tick-sheet but clearer.
- Firebase notifications: when a recitation is recorded, and when an absence is recorded.

## 10. What the manager sees

- **Per circle:** number of students, attendance rate this month, pages recited this month, with a simple comparison across circles.
- **Needs attention** (the most important part):
  - Students who haven't recited in two weeks or more.
  - Students with frequent absences.
  - Circles that had no session opened on a scheduled day.
- **Any student's record** in the mosque, the same view parents see.
- Exact thresholds (e.g. what "frequent absences" means): **designer's call: left to the builder**, with sensible defaults.

## 11. Admin dashboard (web, React)

- Add a mosque with its manager's number, and send the manager an invite code.
- Deactivate a mosque (no data deletion).
- Change a mosque's manager.
- Reissue the manager's invite code.

## 12. Left to the builder

- Detailed database and API design.
- Authentication after first login (tokens, session length).
- Code format, length, and expiry.
- How the mushaf is stored in the app (size, compression, fonts).
- Whether the app works offline, to whatever degree fits reality.
- Hosting and deployment.
- Remaining screens not yet designed, within the same visual identity.
