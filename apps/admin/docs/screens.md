# Approved dashboard mockups

The dashboard's look and its main screens were approved by the owner on 2026-11-12, in the
brainstorming session for the design (`docs/superpowers/specs/2026-11-12-sunbula-admin-design.md`).
Open the HTML files in a browser. The Arabic copy in them is approved copy, used verbatim; every
other string in `src/core/i18n/ar.ts` is marked `// Provisional: not in a mockup.` until the owner
approves it.

| Area | File | What was approved |
|---|---|---|
| The look | `mockups/visual-style.html` | Option A, "like the phone app": the night-green arched header, Reem Kufi titles, white cards; the mosques list as cards with مفعّل / بانتظار المدير / موقوف. |
| Adding a mosque | `mockups/add-flow.html` | (1) the add form over the mosques page; (2) the code straight after adding, with WhatsApp and copy, shown once; (3) a mosque's page with its four actions and the note on deactivation. |
| Two admin-only jobs | `mockups/extra-jobs.html` | (1) forgot password: look up a phone, see whose it is and send a new code; (2) a deactivated mosque's students, each with a transfer code. |

## Screens without a mockup

Built in the same style and awaiting the owner's approval with their strings: sign-in and the
first sign-in with a code; the empty, loading and failure states; the confirmation sheets; the
transfer code sheet (its strings come from the phone app's approved transfer screen); the admins
tab (المشرفون).

## Decisions made while approving

- **Phone, not email:** admins sign in with a phone number and password, like everyone else.
- **No download link in invites:** the message names the app (or the dashboard, for an admin)
  and the code; the owner removed the link (2026-11-12).
- **The owner admin** is created on the server with the CLI and can never be removed or sent a
  code from the dashboard.
