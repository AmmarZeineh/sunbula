# Approved screen mockups

Every screen in the app is built from one of these mockups. The owner approved all of them, between 2026-11-08 and 2026-11-09. Open the HTML files in a browser. Each file shows several phones; a file with options lists the one the owner chose. The Arabic copy in the mockups is approved copy: use it verbatim.

The visual rules behind all of them are in the spec, section 4 (`docs/superpowers/specs/2026-11-08-sunbula-mobile-design.md`).

| Area | File | What was approved |
|---|---|---|
| Teacher class screen, bottom bar | `mockups/premium-nav.html` | Option B: the mihrab tab bar (الطلاب, **الحلقة**, حسابي), and the next-student lifted card. |
| End of class | `mockups/end-session.html` | Option 2: the card that rises above the bar once the first student has recited, plus the "recited today" list. Also the end-of-session summary (tally, who didn't recite or was absent, pages today, send status, تم and العودة إلى التسميع). |
| Role chooser | `mockups/role-chooser.html` | Option A: large cards, one per role. People with one role skip it. |
| Manager home | `mockups/manager-home.html` | Option C: circles first, with the "needs follow-up" line and the "+" in the header. Manager bar: الطلاب, **المسجد**, حسابي. |
| Sign-in and invite | `mockups/m-auth.html` | Sign-in; invite step 1 (phone and 8-character code, with the wrong-code error); invite step 2 (choose and confirm the password). |
| Attendance and recitation | `mockups/m-class.html` | Attendance with حاضر / غائب buttons per student, "…" for متأخر and معذور, and the "الكل حاضر" shortcut; the attendance-done card "بدء التسميع"; the mushaf page during recitation (no tab bar, mistake counts in the header, last time's mistakes on this page dotted); the mistake sheet; the finish summary with the four grades, the note and "حفظ وإرسال للأهل". |
| Student record | `mockups/m-record.html` | The record (pages memorized with app vs paper split, last recitations, month attendance squares); memorization detail with the 30 juz arches and per-surah status; add from paper by juz or surah. |
| Parents | `mockups/m-parent.html` | Children list with today's status; a child's page (today's recitation lifted, progress, attendance, earlier recitations); the read-only page with mistakes and a color key; the two notifications. Parent bar: التسميعات, **أبنائي**, حسابي. |
| Manager: circles and people | `mockups/m-manager1.html` | A circle (today's class card, إضافة طالب / تغيير الأستاذ / تعديل الحلقة, students); add a circle (days from Saturday); add a student (with ولد / بنت and up to four parents); send the invite over WhatsApp. |
| Follow-up, transfers, account, states | `mockups/m-last.html` | Needs follow-up (three groups); transfer code (create, shown once); receiving a transfer (code + circle); account with unsent and refused records and the sign-out block; empty, loading (placeholder rows) and connection error. |
| Loading and failure (app-wide) | `mockups/m-feedback.html` | Owner choices: **L3** (arch veil) when an action is running, **F2** (card dropping from the top, rose edge; emerald for success) as the app's snackbar, including wrong input with a rose border on the field. Screens that fetch data load with gold-tinted shimmer in the shape of their layout (owner); actions use L3; a screen whose data failed to load shows the full failure card with "إعادة المحاولة" (owner). See spec section 4. |
| A screen that couldn't load | `mockups/m-noconn.html` | Option A (owner): centered failure with the arch and no-signal sign, title, help line, "إعادة المحاولة". With saved data on the phone: option C (compact rose-edged card + "تحديث", content stays, "آخر تحديث: …"). |
| Recitation flow (platform spec) | `mockups/platform-recitation-flow-v3.html` | The original flow, before the restyle. The flow still holds; the look is `m-class.html`. |

## Decisions made while approving

- **Mistake colors:** نسيان `#B23A36` on `#F6E3E0`; تشكيل `#9A6B12` on `#F6ECD6`; لفظ `#B0552C` on `#F5E4DA`; تردّد `#7A6A2A` on `#EFEBD8`; تجويد `#2F6A86` on `#E0ECF2`; تلقين `#7E3358` on `#F1E1E9`.
- **Ayah markers:** the end-of-ayah ornament with the number inside, as in the printed mushaf. The QPC fonts draw it; the mockups only imitate it with Amiri Quran.
- **Boy or girl:** each student has one, so the copy says سمّع / غاب or سمّعت / غابت. Students without it (added before the change) get neutral wording.
- **App icon:** the owner will supply it. The arch mark in the mockups is a placeholder.
- **Mushaf text in mockups** comes from `packages/quran-data`; the font there is a stand-in, not the release font.

## Approved without a mockup (owner, 2026-11-12)

The owner approved these from screenshots and a review page, as built:

- **Screens:** the manager's students tab and a student's menu (record, parent invite, transfer code); a new invite for a parent; change teacher; edit circle; edit your name; change password.
- **Copy:** every string whose description in `lib/l10n/app_ar.arb` says "Approved by the owner on 2026-11-12 (no mockup)".
- **Unsent records** are counted per record: each student's attendance mark is one, so a class of three plus one recitation shows ٤.
- **Silent students:** a student not heard reciting for 14 days shows in red on the circle's page.
- **Circle badge:** one letter, the first of the circle's name.
- **iPhone only:** the iOS app does not target iPad.
- **Paper sheet:** the copy for adding several juz or surahs, the surah search, removing an entry and its confirmation (PR #3).
