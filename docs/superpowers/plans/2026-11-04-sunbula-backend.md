# Sunbula Backend & Quran Data Implementation Plan (Plan 1 of 3)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A tested NestJS API plus a verified Madani-mushaf dataset that together implement every server-side behavior in the Sunbula spec, ready for the Flutter app (Plan 2) and the React admin (Plan 3) to consume.

**Architecture:** pnpm monorepo. `packages/quran-data` builds and verifies the mushaf dataset from Tanzil + QUL sources. `packages/contracts` holds zod request/response schemas shared by the API and the React admin. `apps/api` is NestJS organized by feature module, each module split into `domain/` (pure TS, no framework imports), `application/` (use cases, ports), `infrastructure/` (Prisma, argon2, JWT, FCM adapters) and `presentation/` (controllers). Dependencies point inward and are enforced by dependency-cruiser.

**Tech Stack:** Node ≥ 22, pnpm 9 workspaces, TypeScript 5 (strict), NestJS 11, Prisma 6 + PostgreSQL 16, `@nestjs-cls/transactional` (Prisma adapter) for unit-of-work, zod + `nestjs-zod`, `@nestjs/swagger` (OpenAPI for Flutter codegen), argon2, `@nestjs/jwt`, `@nestjs/throttler`, `libphonenumber-js`, `firebase-admin`, `uuid` (v7), Jest + `@swc/jest`, Testcontainers (`@testcontainers/postgresql`), supertest, dependency-cruiser.

**Spec:** `docs/superpowers/specs/2026-11-04-sunbula-design.md`

**Plan series:** Plan 1 (this) backend + Quran data. Plan 2 Flutter app (manager / teacher / guardian). Plan 3 React admin dashboard. Each is written after the previous one ships, against the real OpenAPI document this plan produces.

## Global Constraints

- All code, identifiers, comments, commit messages, and Markdown in English. User-facing strings (WhatsApp invite text, push notification text) in Arabic, exactly as given in this plan.
- Clean Architecture: no file under any `domain/` may import `@nestjs/*`, `@prisma/*`, or any `infrastructure/` path. Enforced by `.dependency-cruiser.cjs`; `pnpm lint:arch` must pass in every task.
- TypeScript `strict: true`, `noUncheckedIndexedAccess: true`. No `any` outside generated code.
- Mushaf: Madani, 604 pages, Hafs riwaya. 114 surahs, 6236 ayahs. Quran text is read-only: no endpoint, script, or migration writes or edits it after build.
- A mistake is stored as a reference `(surah, ayah, wordIndex)`, never as word text.
- No hard deletes of any business record (accounts, mosques, circles, students, sessions, attendance, recitations, paper history). Use `status`/`archivedAt`/`revokedAt`.
- One manager per mosque. One teacher per circle. A student belongs to exactly one circle at a time. A student can have several guardians.
- Phone number is the identity of a person. Default region `SY` (+963). Stored in E.164.
- No SMS anywhere. Invites go out via a `wa.me` link opened on the sender's phone.
- Grades: `EXCELLENT` (ممتاز), `VERY_GOOD` (جيد جداً), `GOOD` (جيد), `REPEAT` (يُعاد). `REPEAT` does not count toward memorization.
- Mistake types: `FORGOT` (نسيان), `DIACRITICS` (تشكيل), `PRONUNCIATION` (لفظ), `HESITATION` (تردّد), `TAJWEED` (تجويد), `PROMPTED` (تلقين).
- Attendance: `PRESENT`, `ABSENT`, `LATE`, `EXCUSED`.
- Corrections: the recorder may edit their own recitation/attendance for 24 hours after `recordedAt`; the manager of the record's mosque may edit at any time. Every edit writes a revision (who, when, before, after). Edits never trigger a notification.
- Local time zone for "today", sessions, and month boundaries: `Asia/Damascus`.
- IDs are UUIDv7. API prefix `/api/v1`. Errors are `{ "error": { "code": "SCREAMING_SNAKE", "message": string } }` with stable codes the apps map to Arabic.
- Git: the repo does not exist yet; Task 1 creates it. `.superpowers/` and `packages/quran-data/sources/` are gitignored.

## Review Focus

1. **Phone formats from real people** (`0944 123 456`, `+963 944 123 456`, `00963944123456`, `944123456`) must all resolve to the same account; a second account for the same person silently splits their roles. Tests: Task 2 (`PhoneNumber`) and Task 7 (redeem with a differently formatted number logs into the same account).
2. **Flaky network retries**: a teacher in Syria taps "save" twice or the request is retried after a timeout; this must not create two recitations or send two notifications. Tests: Task 15 (same `idempotencyKey` returns the first recitation, one outbox row) and Task 14 (re-opening a session for the same date returns the same session).
3. **Cross-mosque and cross-family access**: a teacher in mosque A, a guardian of another child, or the old mosque after a transfer must get `403` on records they should not see. Tests: Task 11, Task 12, Task 15.
4. **Damascus day boundary**: at 23:30 Damascus time (20:30 or 21:30 UTC) "today" is still the local date, and at 00:30 it is the next one; sessions, the 24-hour edit window and monthly stats follow local time. Tests: Task 14 and Task 18.
5. **Recitation data that cannot exist in the mushaf**: reversed ranges, ayah 0 or 287 of Al-Baqarah, a mistake outside the recited range, two mistakes on one word. All must be rejected with a specific error code, never stored. Tests: Task 15.

---

## File Structure

```
package.json, pnpm-workspace.yaml, tsconfig.base.json, .editorconfig, .gitignore
.dependency-cruiser.cjs, eslint.config.mjs, .prettierrc, docker-compose.yml
packages/
  quran-data/
    src/model.ts                 canonical dataset types
    src/canonical-counts.ts      114-surah ayah-count table
    src/adapters/tanzil.ts       Tanzil Uthmani + metadata → canonical ayahs
    src/adapters/qul.ts          QUL layout/words → canonical words with page/line
    src/normalize.ts             letter-skeleton normalization for cross-checking
    src/validate.ts              all integrity checks
    src/build.ts                 CLI: sources/ → dist/mushaf-v1.json + .sha256
    LICENSES.md                  source + license record
    test/*.spec.ts
  contracts/
    src/index.ts + one file per feature (zod schemas, inferred types)
apps/api/
  prisma/schema.prisma, prisma/migrations/
  src/main.ts, src/app.module.ts
  src/shared/domain/             domain-error.ts, clock.ts, ids.ts, phone-number.ts, local-date.ts, labels.ar.ts
  src/shared/application/        actor.ts, access-policy.ts (+ spec)
  src/shared/infrastructure/     prisma/, system-clock.ts, config.ts
  src/shared/presentation/       error.filter.ts, auth.guard.ts, current-actor.decorator.ts, idempotency.ts
  src/modules/<feature>/{domain,application,infrastructure,presentation}/
     features: quran, identity, mosques, circles, students, paper-history,
               attendance, recitation, progress, notifications, dashboard
  src/cli/create-admin.ts
  test/support/test-app.ts       Testcontainers Postgres + Nest app factory + auth helpers
  test/e2e/*.e2e-spec.ts
```

Unit tests sit next to their file as `*.spec.ts`. E2E tests boot the real app against a Testcontainers Postgres.

---

### Task 1: Monorepo, tooling, and health endpoint

**Files:**
- Create: root files listed above; `apps/api` Nest skeleton (`src/main.ts`, `src/app.module.ts`, `src/health/health.controller.ts`); `apps/api/prisma/schema.prisma` (datasource + generator only; models arrive in Task 5); `test/support/test-app.ts`; `test/e2e/health.e2e-spec.ts`
- Move into repo: `docs/superpowers/specs/2026-11-04-sunbula-design.md` (already present)

**Interfaces:**
- Produces: `createTestApp(): Promise<{ app: INestApplication; prisma: PrismaClient; close(): Promise<void> }>` in `test/support/test-app.ts` (starts `postgres:16-alpine` via Testcontainers, runs `prisma migrate deploy`, boots `AppModule` with global prefix `api/v1`, the error filter, and zod validation). Root scripts: `pnpm test`, `pnpm test:e2e`, `pnpm lint`, `pnpm lint:arch`, `pnpm typecheck`.

- [ ] **Step 1:** `git init`, add `.gitignore` (`node_modules`, `dist`, `.env`, `.superpowers/`, `packages/quran-data/sources/`, `coverage`).
- [ ] **Step 2:** Create the workspace (`apps/*`, `packages/*`), `tsconfig.base.json` with the strict flags from Global Constraints, ESLint (typescript-eslint strict), Prettier, `docker-compose.yml` with `postgres:16-alpine` on 5432.
- [ ] **Step 3:** Write `.dependency-cruiser.cjs` with rules: `domain-is-pure` (from `src/**/domain/**` to `@nestjs|@prisma|infrastructure|presentation` → error), `application-no-infra` (from `application/` to `infrastructure|presentation` → error), `no-cross-module-internals` (from `modules/A/**` to `modules/B/(domain|infrastructure)/**` → error; only `modules/B/application/*.port.ts` and `modules/B/index.ts` are importable).
- [ ] **Step 4: Write the failing e2e test**

```ts
it('GET /api/v1/health returns ok', async () => {
  await request(app.getHttpServer()).get('/api/v1/health').expect(200, { status: 'ok' });
});
```

- [ ] **Step 5:** Run `pnpm --filter api test:e2e`. Expected: FAIL (404).
- [ ] **Step 6:** Implement `HealthController` and `createTestApp`.
- [ ] **Step 7:** Run `pnpm --filter api test:e2e && pnpm lint && pnpm lint:arch && pnpm typecheck`. Expected: all pass.
- [ ] **Step 8:** Commit: `chore: scaffold monorepo, api skeleton, architecture rules`.

---

### Task 2: Shared kernel

**Files:**
- Create: `apps/api/src/shared/domain/{domain-error,clock,ids,phone-number,local-date,labels.ar}.ts` + specs; `apps/api/src/shared/infrastructure/system-clock.ts`; `apps/api/src/shared/presentation/error.filter.ts` + spec

**Interfaces:**
- Produces:
  - `class DomainError extends Error { constructor(readonly code: string, message: string, readonly kind: 'validation'|'not_found'|'forbidden'|'conflict'|'unauthorized') }`
  - `interface Clock { now(): Date }`, token `CLOCK`; `SystemClock`; `FixedClock` (test helper, `set(date)`)
  - `newId(): string` (UUIDv7)
  - `class PhoneNumber { static parse(raw: string): PhoneNumber /* throws DomainError('INVALID_PHONE') */; readonly e164: string; toWhatsAppDigits(): string }`
  - `class LocalDate { static today(clock: Clock): LocalDate; static parse(iso: string): LocalDate; readonly iso: string; weekday(): 0|1|2|3|4|5|6 /* 0 = Sunday */; addDays(n): LocalDate; startOfMonth(); isAfter(o); isBefore(o) }` — all computed in `Asia/Damascus`
  - `GRADE_LABEL_AR: Record<Grade, string>` with the labels from Global Constraints; `type Grade`, `type MistakeType`, `type AttendanceStatus` string unions
  - `DomainErrorFilter` maps `kind` → 400/404/403/409/401 and body `{ error: { code, message } }`

- [ ] **Step 1: Write failing tests**

```ts
it.each(['0944123456', '+963 944 123 456', '00963944123456', '944123456', '0944-123-456'])(
  'normalizes %s', raw => expect(PhoneNumber.parse(raw).e164).toBe('+963944123456'));
it('keeps foreign numbers', () => expect(PhoneNumber.parse('+905321234567').e164).toBe('+905321234567'));
it.each(['', '12', 'abc', '+963 12'])('rejects %s', raw =>
  expect(() => PhoneNumber.parse(raw)).toThrow(expect.objectContaining({ code: 'INVALID_PHONE' })));
it('whatsapp digits', () => expect(PhoneNumber.parse('0944123456').toWhatsAppDigits()).toBe('963944123456'));

it('Damascus late evening is still the same local day', () => {
  const clock = new FixedClock(new Date('2026-11-04T20:30:00Z')); // 23:30 Damascus (UTC+3)
  expect(LocalDate.today(clock).iso).toBe('2026-11-04');
});
it('Damascus just after midnight is the next day', () => {
  const clock = new FixedClock(new Date('2026-11-04T21:30:00Z')); // 00:30 Damascus
  expect(LocalDate.today(clock).iso).toBe('2026-11-05');
});
it('filter maps forbidden to 403 with code', () => { /* DomainError('NOT_ALLOWED', ..., 'forbidden') → 403 { error: { code: 'NOT_ALLOWED' } } */ });
```

- [ ] **Step 2:** Run `pnpm --filter api test shared`. Expected: FAIL (modules missing).
- [ ] **Step 3:** Implement. `PhoneNumber` uses `libphonenumber-js/max` with default country `SY` and requires `isValid()`. `LocalDate` uses `Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Damascus' })`; do not hardcode the UTC offset.
- [ ] **Step 4:** Run tests. Expected: PASS. Register `DomainErrorFilter` globally in `main.ts` and `createTestApp`.
- [ ] **Step 5:** Commit: `feat(api): shared kernel (errors, clock, phone, local date)`.

---

### Task 3: Quran dataset builder and verifier

**Files:**
- Create: `packages/quran-data/src/{model,canonical-counts,normalize,validate,build}.ts`, `src/adapters/{tanzil,qul}.ts`, `test/{validate,normalize}.spec.ts`, `test/fixtures/` (tiny synthetic 2-surah dataset), `LICENSES.md`, `README.md` (how to obtain sources)

**Interfaces:**
- Produces (`packages/quran-data/src/model.ts`):

```ts
export interface MushafDataset {
  version: 'madani-hafs-v1';
  surahs: { number: number; nameAr: string; ayahCount: number }[];          // 114
  ayahs: { surah: number; ayah: number; globalIndex: number; juz: number;
           textUthmani: string; wordCount: number }[];                        // 6236
  words: { surah: number; ayah: number; wordIndex: number; page: number;
           line: number; text: string; glyph?: string }[];                     // wordIndex is 1-based, ayah-end markers excluded
  pages: { page: number; lineCount: number }[];                                // 604
}
```

  Output: `packages/quran-data/dist/mushaf-v1.json` and `dist/mushaf-v1.json.sha256`. `dist/` is committed (the API and the Flutter app consume it).
- Sources (manually downloaded into `packages/quran-data/sources/`, documented in README): Tanzil `quran-uthmani.xml` + `quran-data.xml` (metadata: surah names, juz starts); QUL "Madani Mushaf (KFGQPC V1, 604 pages)" layout database and the matching word-by-word Uthmani script for that layout, plus per-page font info for `glyph` if present.

- [ ] **Step 1: Write failing tests** (`validate.spec.ts`, run against fixtures and against real data when present)

```ts
it('accepts the synthetic fixture', () => expect(validate(fixture, { counts: FIXTURE_COUNTS })).toEqual([]));
it('reports a missing ayah', () => expect(validate(dropAyah(fixture, 1, 3), opts)).toContainEqual(expect.objectContaining({ code: 'AYAH_COUNT_MISMATCH', surah: 1 })));
it('reports a word whose skeleton differs from Tanzil', () => expect(validate(alterWord(fixture, 1, 2, 1, 'X'), opts)).toContainEqual(expect.objectContaining({ code: 'TEXT_MISMATCH' })));
it('reports a page gap', () => /* page 2 removed → 'PAGE_SEQUENCE' */);
it('reports words out of mushaf order', () => /* swap two words → 'WORD_ORDER' */);

describe.runIf(realDataPresent)('real Madani dataset', () => {
  it('has no validation errors', () => expect(validate(real, { counts: CANONICAL_AYAH_COUNTS })).toEqual([]));
  it('has 114 surahs, 6236 ayahs, 604 pages', () => { /* exact counts */ });
  it('page 1 is Al-Fatiha 1–7', () => /* every word on page 1 has surah 1, ayahs 1..7 */);
  it('Al-Baqarah starts on page 2', () => /* first word of 2:1 page === 2 */);
  it('An-Naba starts on page 582 and juz 30 starts at 78:1', () => {});
  it('page 604 holds Al-Ikhlas, Al-Falaq, An-Nas only', () => {});
  it('Al-Baqarah has 286 ayahs', () => {});
});
```

- [ ] **Step 2:** Run `pnpm --filter quran-data test`. Expected: FAIL.
- [ ] **Step 3:** Implement `CANONICAL_AYAH_COUNTS` (114 entries, standard Hafs/Kufan count summing to 6236; assert the sum in the module).
- [ ] **Step 4:** Implement `normalize(text): string`: strip all Arabic diacritics, Quranic annotation marks (U+0610–U+061A, U+064B–U+065F, U+0670, U+06D6–U+06ED), tatweel, and unify alef variants (أإآٱ → ا), alef maqsura → ya, hamza carriers kept as letters. Used only for cross-source comparison, never for display.
- [ ] **Step 5:** Implement `validate(ds, opts): ValidationIssue[]` with codes: `SURAH_COUNT`, `AYAH_COUNT_MISMATCH`, `GLOBAL_INDEX_SEQUENCE`, `PAGE_SEQUENCE` (1..604 contiguous, each with ≥1 word), `WORD_ORDER` (words sorted by `(page, line)` equal words sorted by `(globalIndex, wordIndex)`), `WORD_INDEX_SEQUENCE` (1..wordCount per ayah), `TEXT_MISMATCH` (normalized concatenation of QUL words of an ayah equals normalized Tanzil ayah, ignoring spaces), `JUZ_START` (juz boundaries match Tanzil metadata).
- [ ] **Step 6:** Implement the two adapters after inspecting the downloaded source files (map their actual columns to `MushafDataset`; document the mapping in README). Implement `build.ts`: read sources → merge (Tanzil gives ayah text/metadata, QUL gives words/page/line/glyph) → `validate` → exit code 1 and print every issue if any → else write JSON (stable key order) and its sha256.
- [ ] **Step 7:** Run `pnpm --filter quran-data build && pnpm --filter quran-data test`. Expected: build prints `OK 114 surahs, 6236 ayahs, 604 pages`, all tests PASS including the real-data block.
- [ ] **Step 8:** Fill `LICENSES.md`: source URLs, download date, license text/terms for Tanzil text, QUL data, and KFGQPC fonts. If the KFGQPC page fonts are not licensable, record that and omit `glyph` (spec fallback).
- [ ] **Step 9:** Commit: `feat(quran-data): verified Madani Hafs dataset builder`.

---

### Task 4: Quran module in the API (`MushafIndex`)

**Files:**
- Create: `apps/api/src/modules/quran/domain/{ayah-ref,word-ref,mushaf-index}.ts` + spec; `infrastructure/dataset.loader.ts`; `quran.module.ts`; `index.ts`

**Interfaces:**
- Consumes: `packages/quran-data/dist/mushaf-v1.json` (+ `.sha256`).
- Produces:

```ts
type AyahRef = { surah: number; ayah: number };
type WordRef = { surah: number; ayah: number; word: number };
type AyahRange = { from: AyahRef; to: AyahRef };
class MushafIndex {                       // pure domain, built from MushafDataset
  globalIndex(ref: AyahRef): number;      // throws DomainError('INVALID_AYAH')
  assertWord(ref: WordRef): void;         // throws 'INVALID_WORD'
  assertRange(r: AyahRange): void;        // throws 'INVALID_RANGE' when from > to
  inRange(w: WordRef, r: AyahRange): boolean;
  pagesOf(r: AyahRange): number[];        // ascending, distinct
  juzRange(juz: number): AyahRange;       // throws 'INVALID_JUZ'
  surahRange(surah: number): AyahRange;   // throws 'INVALID_SURAH'
  surahNameAr(surah: number): string;
  wordsOfPage(page: number): readonly WordRef[];
  wordCountOfAyah(globalIndex: number): number;
  readonly totalWords: number;
}
```

  Nest provider token `MUSHAF_INDEX`; `QuranModule` is global. The loader verifies the sha256 and throws at startup on mismatch.

- [ ] **Step 1: Write failing tests** (against the real dataset)

```ts
it('global index of 1:1 is 1 and 114:6 is 6236', () => {});
it('rejects 2:287 and 0:1', () => expect(() => idx.globalIndex({ surah: 2, ayah: 287 })).toThrow(expect.objectContaining({ code: 'INVALID_AYAH' })));
it('rejects reversed range 78:10 → 78:1', () => { /* 'INVALID_RANGE' */ });
it('pagesOf An-Naba 1–40 is [582, 583]', () => {});
it('juzRange(30).from is 78:1, .to is 114:6', () => {});
it('inRange is false for a word in 78:41-equivalent outside range', () => { /* 79:1 word 1 not in 78:1–78:40 */ });
it('loader throws on checksum mismatch', () => {});
```

- [ ] **Step 2:** Run, expect FAIL. **Step 3:** Implement (precompute arrays; O(1) lookups). **Step 4:** Run, expect PASS; `pnpm lint:arch` passes.
- [ ] **Step 5:** Commit: `feat(api): mushaf index`.

---

### Task 5: Persistence foundation and accounts table

**Files:**
- Create: `apps/api/prisma/schema.prisma` (datasource, generator, `Account`, `RefreshToken`, `Invite`), first migration; `src/shared/infrastructure/prisma/{prisma.service,prisma.module}.ts`; transactional setup in `app.module.ts`

**Interfaces:**
- Produces: Prisma models

```prisma
model Account { id String @id @db.Uuid  phone String @unique  passwordHash String?  isPlatformAdmin Boolean @default(false)  createdAt DateTime @default(now()) }
model Invite  { id String @id @db.Uuid  accountId String @db.Uuid  codeHash String @unique  expiresAt DateTime  failedAttempts Int @default(0)  usedAt DateTime?  revokedAt DateTime?  issuedBy String @db.Uuid  createdAt DateTime @default(now()) }
model RefreshToken { id String @id @db.Uuid  accountId String @db.Uuid  family String @db.Uuid  tokenHash String @unique  expiresAt DateTime  rotatedAt DateTime?  revokedAt DateTime? }
```

  `TransactionHost<TransactionalAdapterPrisma>` available for injection; `@Transactional()` usable on application services.
- [ ] **Step 1:** Write failing e2e: `createTestApp()` then `prisma.account.create(...)` inside a `@Transactional` test service that throws → row not present.
- [ ] **Step 2:** Run, expect FAIL. **Step 3:** Implement. **Step 4:** Run, expect PASS.
- [ ] **Step 5:** Commit: `feat(api): prisma + transactional unit of work`.

---

### Task 6: Identity domain (invite codes, passwords)

**Files:**
- Create: `apps/api/src/modules/identity/domain/{account,invite,invite-code}.ts` + specs; `application/{password-hasher.port,account.repository.port,invite.repository.port,token.port}.ts`; `infrastructure/{argon2-hasher,prisma-account.repository,prisma-invite.repository}.ts`

**Interfaces:**
- Produces:
  - `InviteCode.generate(): { plain: string; hash: string }` — 8 chars from alphabet `23456789ABCDEFGHJKMNPQRSTUVWXYZ`; `InviteCode.hash(plain, pepper)` = sha256(pepper + normalized plain); normalization uppercases and strips spaces/dashes.
  - `class Invite { static issue(accountId, issuedBy, clock): { invite: Invite; plainCode: string }; redeem(plainCodeHash, clock): void; registerFailure(): void; revoke(clock): void }` — `expiresAt = issuedAt + 7 days`; redeem throws `INVITE_EXPIRED`, `INVITE_USED`, `INVITE_REVOKED`, `INVITE_LOCKED` (after `failedAttempts >= 5`).
  - `AccountRepository { findByPhone(p: PhoneNumber); findById(id); upsertByPhone(p): Account /* creates with null password */; save(a) }`
  - `InviteRepository { findActiveByAccount(accountId); findByCodeHash(h); save(i); revokeAllForAccount(accountId, at) }`
  - `PasswordHasher { hash(p): Promise<string>; verify(hash, p): Promise<boolean> }`
- [ ] **Step 1: Write failing tests**

```ts
it('code uses only unambiguous characters and is 8 long', () => expect(InviteCode.generate().plain).toMatch(/^[2-9A-HJKMNP-Z]{8}$/));
it('normalizes "ab2c-d3ef " to the same hash as "AB2CD3EF"', () => {});
it('expires after 7 days', () => { /* redeem at issuedAt+7d+1s → INVITE_EXPIRED */ });
it('cannot be used twice', () => { /* INVITE_USED */ });
it('locks after 5 failures', () => { /* 5x registerFailure → redeem throws INVITE_LOCKED */ });
it('password shorter than 8 rejected', () => { /* Account.setPassword('1234567') → PASSWORD_TOO_SHORT */ });
```

- [ ] **Step 2:** Run, FAIL. **Step 3:** Implement. **Step 4:** Run, PASS. **Step 5:** Commit: `feat(identity): invite and account domain`.

---

### Task 7: Auth use cases and endpoints

**Files:**
- Create: `identity/application/{issue-invite.service,redeem-invite.use-case,login.use-case,refresh.use-case,logout.use-case}.ts` + specs; `identity/infrastructure/jwt-token.service.ts`; `identity/presentation/auth.controller.ts`; `shared/presentation/{auth.guard,current-actor.decorator}.ts`; `packages/contracts/src/auth.ts`; `test/e2e/auth.e2e-spec.ts`

**Interfaces:**
- Produces:
  - `IssueInviteService.issue(targetAccountId: string, issuedBy: string): Promise<{ code: string; expiresAt: Date; whatsappUrl: string; message: string }>` — revokes previous active invites of that account; **caller is responsible for authorization**; exported via `identity/index.ts` for other modules.
  - Message text (exact):
    `السلام عليكم، تمت دعوتك إلى تطبيق سنبلة لمتابعة حلقات تحفيظ القرآن الكريم.\nرمز الدعوة: {code}\nحمّل التطبيق من: {APP_DOWNLOAD_URL}\nثم افتح التطبيق وأدخل رقم هاتفك ورمز الدعوة.`
    `whatsappUrl = https://wa.me/{target.toWhatsAppDigits()}?text={encodeURIComponent(message)}`
  - `POST /auth/redeem { phone, code, password }` → `{ accessToken, refreshToken }`. Sets password, marks invite used, revokes all refresh tokens of the account (acts as password reset).
  - `POST /auth/login { phone, password }` → tokens; wrong phone or password → `INVALID_CREDENTIALS` (same code for both).
  - `POST /auth/refresh { refreshToken }` → new pair; rotated token reused → revoke whole family, `REFRESH_REUSED`.
  - `POST /auth/logout { refreshToken }` → 204.
  - Access token: JWT HS256, 15 min, `sub = accountId`. Refresh: 32 random bytes base64url, stored sha256, 90 days.
  - `AuthGuard` (global, `@Public()` opt-out) → `@CurrentActor() actor: Actor` where `type Actor = { accountId: string }`.
  - Throttling: `/auth/*` 10 requests/min per IP; failed redeem increments `failedAttempts` on the invite of the account identified by `phone`.
- [ ] **Step 1: Write failing e2e tests**

```ts
it('redeems with a differently formatted phone and logs into the same account', async () => {
  const { code } = await seedInvite('+963944123456');
  const r = await post('/auth/redeem', { phone: '0944 123 456', code, password: 'sunbula-pass' }).expect(200);
  expect(jwtSub(r.body.accessToken)).toBe(accountIdOf('+963944123456'));
});
it('second redeem of same code → 409 INVITE_USED', () => {});
it('5 wrong codes then right code → 409 INVITE_LOCKED', () => {});
it('reissuing makes the old code fail with INVITE_REVOKED', () => {});
it('redeem revokes existing refresh tokens', () => {});
it('login with wrong password and unknown phone both → 401 INVALID_CREDENTIALS', () => {});
it('reusing a rotated refresh token → 401 REFRESH_REUSED and the new token also stops working', () => {});
it('whatsappUrl targets 963944123456 and contains the code', () => {});
```

- [ ] **Step 2:** Run, FAIL. **Step 3:** Implement. **Step 4:** Run, PASS. **Step 5:** Commit: `feat(identity): invite redeem, login, refresh rotation`.

---

### Task 8: Access policy, admin bootstrap, `/me`

**Files:**
- Create: `shared/application/{actor,access-policy}.ts` + spec; `src/cli/create-admin.ts`; `identity/presentation/me.controller.ts`; `packages/contracts/src/me.ts`; `test/e2e/me.e2e-spec.ts`

**Interfaces:**
- Produces:
  - `AccessPolicy` (application service, backed by a `AccessReadPort` that later tasks' Prisma repositories implement):
    `assertPlatformAdmin(actor)`, `assertManagerOf(actor, mosqueId)`, `assertCanTeach(actor, circleId)` (teacher of circle OR manager of its mosque), `assertCanViewStudent(actor, studentId)`, `canViewRecord(actor, record: { studentId: string; mosqueId: string }): Promise<boolean>`. All throw `DomainError('NOT_ALLOWED', ..., 'forbidden')`. Rules for student/record viewing are filled in by Task 11 and Task 12; this task implements admin + the method signatures.
  - `pnpm --filter api cli:create-admin --phone +963... --password ...` creates or promotes an account with `isPlatformAdmin = true`.
  - `GET /me` → `{ accountId, phone, roles: Array<{ role: 'ADMIN' } | { role: 'MANAGER'; mosqueId; mosqueName } | { role: 'TEACHER'; circleId; circleName; mosqueId; mosqueName } | { role: 'GUARDIAN'; studentId; studentName; mosqueName }> }`. Only active mosques/circles; later tasks contribute role sources through a `RoleSource` interface (`listRoles(accountId): Promise<Role[]>`) registered with a multi-provider token `ROLE_SOURCES`.
  - `POST /me/password { currentPassword, newPassword }` → 204.
- [ ] **Step 1:** Write failing tests: non-admin calling an admin-only stub route → 403 `NOT_ALLOWED`; `/me` for a fresh admin returns `roles: [{ role: 'ADMIN' }]`; `/me` without token → 401.
- [ ] **Step 2:** Run, FAIL. **Step 3:** Implement. **Step 4:** Run, PASS. **Step 5:** Commit: `feat(api): access policy, admin bootstrap, /me`.

---

### Task 9: Mosques (admin)

**Files:**
- Create: `modules/mosques/{domain/mosque.ts, application/*.use-case.ts, infrastructure/prisma-mosque.repository.ts, presentation/admin-mosques.controller.ts}`; migration adding `Mosque`; `packages/contracts/src/mosques.ts`; `test/e2e/mosques.e2e-spec.ts`

**Interfaces:**
- Produces:
  - `model Mosque { id, name, status ('ACTIVE'|'DEACTIVATED'), managerAccountId, createdAt, deactivatedAt? }`
  - Admin routes: `POST /admin/mosques { name, managerPhone }` → `{ mosque, invite? }` (invite only when the manager account has no password); `GET /admin/mosques`; `PATCH /admin/mosques/:id { name }`; `POST /admin/mosques/:id/deactivate`; `POST /admin/mosques/:id/reactivate`; `PUT /admin/mosques/:id/manager { managerPhone }` → `{ mosque, invite? }`; `POST /admin/mosques/:id/manager/invite` → invite.
  - `MosqueRoleSource` (MANAGER roles), `AccessReadPort.managerOf(mosqueId)`.
  - Deactivated mosque: every write route in any module scoped to it returns 409 `MOSQUE_DEACTIVATED`; reads stay allowed.
- [ ] **Step 1:** Failing e2e: admin creates mosque with `0944…` → manager `/me` (after redeem) shows MANAGER role; non-admin → 403; existing account with password as new manager → response has no `invite`, role appears; replacing the manager removes the old manager's role; deactivated mosque disappears from manager `/me` roles and blocks writes (assert in Task 10 test).
- [ ] **Step 2–4:** Run FAIL, implement, run PASS.
- [ ] **Step 5:** Commit: `feat(mosques): admin mosque management`.

---

### Task 10: Circles, schedule, teachers (manager)

**Files:**
- Create: `modules/circles/...` (same four layers); migration adding `Circle`; `contracts/src/circles.ts`; `test/e2e/circles.e2e-spec.ts`

**Interfaces:**
- Produces:
  - `model Circle { id, mosqueId, name, teacherAccountId, scheduleDays Int[] /* 0=Sun..6=Sat */, status ('ACTIVE'|'ARCHIVED'), createdAt, archivedAt? }`
  - `POST /mosques/:mosqueId/circles { name, teacherPhone, scheduleDays }` → `{ circle, invite? }`; `GET /mosques/:mosqueId/circles`; `PATCH /circles/:id { name?, scheduleDays? }`; `PUT /circles/:id/teacher { teacherPhone }` → `{ circle, invite? }`; `POST /circles/:id/archive`; `POST /circles/:id/teacher/invite`. All require `assertManagerOf`.
  - `scheduleDays` validated: distinct integers 0..6, at least one.
  - `CircleRoleSource` (TEACHER roles), `AccessReadPort.circle(circleId) → { mosqueId, teacherAccountId, status }`.
- [ ] **Step 1:** Failing e2e: manager of mosque A cannot create a circle in mosque B (403); manager can be the teacher of their own circle (same account gets MANAGER + TEACHER roles in `/me`); `scheduleDays: [7]` → 400; changing a circle's teacher moves the TEACHER role; write on circle in deactivated mosque → 409 `MOSQUE_DEACTIVATED`.
- [ ] **Step 2–4:** FAIL, implement, PASS.
- [ ] **Step 5:** Commit: `feat(circles): circles, schedules, teachers`.

---

### Task 11: Students, guardians, enrollment history

**Files:**
- Create: `modules/students/...`; migration adding `Student`, `StudentGuardian`, `Enrollment`; `contracts/src/students.ts`; `test/e2e/students.e2e-spec.ts`; extend `access-policy.ts` + spec

**Interfaces:**
- Produces:
  - `model Student { id, fullName, status ('ACTIVE'|'INACTIVE'), currentCircleId?, currentMosqueId?, createdAt }`
  - `model StudentGuardian { studentId, accountId, addedBy, addedAt, removedAt? }` (unique active pair)
  - `model Enrollment { id, studentId, circleId, mosqueId, startedAt, endedAt? }` — exactly one open enrollment per active student.
  - `POST /circles/:circleId/students { fullName, guardianPhones: string[] /* ≥1 */ }` → `{ student, invites: { phone, invite? }[] }` (`assertCanTeach`).
  - `GET /circles/:circleId/students`, `GET /mosques/:mosqueId/students` (manager), `GET /students/:id`.
  - `PATCH /students/:id { fullName }`; `POST /students/:id/deactivate` (closes enrollment).
  - `POST /students/:id/guardians { phone }` → `{ invite? }`; `DELETE /students/:id/guardians/:accountId` (sets `removedAt`); `POST /students/:id/guardians/:accountId/invite`.
  - `POST /students/:id/move { circleId }` — manager only, target circle in the same mosque; closes and opens enrollment.
  - `GuardianRoleSource` (GUARDIAN roles).
  - Access rules (implement in `AccessPolicy`): view student = active guardian OR manager of `currentMosqueId` OR teacher of `currentCircleId` OR manager of any mosque in the student's enrollment history. `canViewRecord(actor, { studentId, mosqueId })` = guardian OR manager of current mosque OR teacher of current circle OR manager of `record.mosqueId`.
- [ ] **Step 1: Failing tests** — unit (`access-policy.spec.ts`) for every rule above incl. negatives; e2e:

```ts
it('teacher adds student with two guardians; both get GUARDIAN role after redeem', () => {});
it('teacher of circle X cannot add student to circle Y', () => { /* 403 */ });
it('guardian of child A cannot GET child B', () => { /* 403 */ });
it('teacher in mosque A cannot GET a student in mosque B', () => { /* 403 */ });
it('move to a circle in another mosque → 400 CIRCLE_NOT_IN_MOSQUE', () => {});
it('after move, old teacher gets 403 and new teacher 200', () => {});
it('removed guardian loses access', () => {});
```

- [ ] **Step 2–4:** FAIL, implement, PASS.
- [ ] **Step 5:** Commit: `feat(students): students, guardians, enrollments, access rules`.

---

### Task 12: Transfers between mosques

**Files:**
- Create: `modules/students/application/{create-transfer-code,redeem-transfer}.use-case.ts` + specs; migration adding `TransferCode`; extend contracts + `test/e2e/transfers.e2e-spec.ts`

**Interfaces:**
- Produces:
  - `model TransferCode { id, studentId, codeHash, expiresAt, usedAt?, createdBy }` — reuses `InviteCode.generate/hash`, 7-day expiry, single use.
  - `POST /students/:id/transfer-codes` (active guardian OR manager of current mosque) → `{ code, expiresAt }`. Possession of the code is the guardian's consent; a new code revokes older ones.
  - `POST /mosques/:mosqueId/transfers { code, circleId }` (manager of target mosque; circle must belong to it) → `{ student }`. Closes old enrollment, opens new one, updates `currentMosqueId/currentCircleId`. Guardians unchanged.
- [ ] **Step 1: Failing e2e**

```ts
it('new mosque manager sees records created in the old mosque', () => { /* seed recitation via Prisma in old mosque, transfer, GET as new manager → 200 */ });
it('old mosque manager still reads old records but gets 403 on records created after transfer', () => {});
it('code is single use and expires after 7 days', () => {});
it('target circle from a different mosque → 400 CIRCLE_NOT_IN_MOSQUE', () => {});
```

  (Recitation reads land in Task 15; until then assert through `AccessPolicy.canViewRecord` in an e2e harness, and add the HTTP assertions to Task 15's suite.)
- [ ] **Step 2–4:** FAIL, implement, PASS.
- [ ] **Step 5:** Commit: `feat(students): mosque-to-mosque transfer with consent code`.

---

### Task 13: Paper history

**Files:**
- Create: `modules/paper-history/...`; migration adding `PaperHistoryEntry`; contracts; `test/e2e/paper-history.e2e-spec.ts`

**Interfaces:**
- Produces:
  - `model PaperHistoryEntry { id, studentId, mosqueId, kind ('JUZ'|'SURAH'), number Int, enteredBy, enteredAt, revokedAt?, revokedBy? }`
  - `POST /students/:id/paper-history { entries: { kind, number }[] }` (`assertCanTeach` on current circle); `GET /students/:id/paper-history`; `POST /paper-history/:entryId/revoke`.
  - Port for Task 16: `PaperHistoryReader.activeRanges(studentId): Promise<AyahRange[]>` (via `MushafIndex.juzRange/surahRange`).
- [ ] **Step 1:** Failing tests: `{ kind: 'JUZ', number: 31 }` → 400 `INVALID_JUZ`; `SURAH 115` → 400 `INVALID_SURAH`; duplicate active entry is ignored (idempotent); revoked entry excluded from `activeRanges`.
- [ ] **Step 2–4:** FAIL, implement, PASS.
- [ ] **Step 5:** Commit: `feat(paper-history): record pre-app memorization`.

---

### Task 14: Sessions and attendance

**Files:**
- Create: `modules/attendance/{domain/{session,attendance-record,edit-window}.ts, ...}` + specs; migration adding `Session`, `AttendanceRecord`, `Revision`; contracts; `test/e2e/attendance.e2e-spec.ts`

**Interfaces:**
- Produces:
  - `model Session { id, circleId, mosqueId, date String /* YYYY-MM-DD local */, kind ('SCHEDULED'|'EXTRA'), openedBy, openedAt }` — unique `(circleId, date)`.
  - `model AttendanceRecord { id, sessionId, studentId, mosqueId, status, recordedBy, recordedAt, updatedAt }` — unique `(sessionId, studentId)`.
  - `model Revision { id, entityType ('RECITATION'|'ATTENDANCE'), entityId, editedBy, editedAt, before Json, after Json }` (shared with Task 15).
  - `EditWindow.assertCanEdit(actor, record: { recordedBy; recordedAt; mosqueId }, isManagerOfMosque: boolean, clock)` → throws `EDIT_WINDOW_CLOSED` when actor is the recorder, not manager, and `now > recordedAt + 24h`; throws `NOT_ALLOWED` when actor is neither recorder nor manager. Used by Task 15.
  - `GET /circles/:id/sessions/today` → `{ date, scheduled: boolean, session: Session | null, students: { id, fullName, status?: AttendanceStatus }[] }`.
  - `POST /circles/:id/sessions { date? }` → session; default today (Damascus). Allowed dates: today and the previous 7 days, else 400 `SESSION_DATE_OUT_OF_RANGE`. Idempotent per `(circleId, date)`. `kind = scheduleDays.includes(date.weekday()) ? 'SCHEDULED' : 'EXTRA'`.
  - `PUT /sessions/:id/attendance { records: { studentId, status }[] }` — upsert; student must be enrolled in the circle on that date; new `ABSENT` (first record, or edit from non-absent) enqueues `ABSENCE_RECORDED` via `NotificationOutbox` port from Task 17 (define the port here: `NotificationOutbox.enqueue(event: OutboxEvent): Promise<void>`, with a no-op adapter until Task 17); edits write `Revision` and go through `EditWindow`.
  - `GET /students/:id/attendance?month=YYYY-MM` (`canViewRecord` per record).
- [ ] **Step 1: Failing tests**

```ts
it('at 2026-11-04T20:30Z today is 2026-11-04 (Wednesday) and scheduled for [3]', () => {});
it('at 2026-11-04T21:30Z today is 2026-11-05', () => {});
it('opening the same date twice returns the same session id', () => {});
it('opening 8 days ago → 400 SESSION_DATE_OUT_OF_RANGE', () => {});
it('teacher edits own attendance after 25h → 403 EDIT_WINDOW_CLOSED; manager can; revision row written', () => {});
it('marking ABSENT enqueues exactly one ABSENCE_RECORDED; re-saving ABSENT enqueues none', () => {});
it('student not in circle → 400 STUDENT_NOT_IN_CIRCLE', () => {});
```

- [ ] **Step 2–4:** FAIL, implement, PASS.
- [ ] **Step 5:** Commit: `feat(attendance): sessions, attendance, edit window, revisions`.

---

### Task 15: Recitation

**Files:**
- Create: `modules/recitation/{domain/{recitation,mistake}.ts, application/{submit-recitation,correct-recitation,get-recitation,list-recitations}.use-case.ts, infrastructure/..., presentation/recitations.controller.ts}` + specs; migration adding `Recitation`, `Mistake`; `shared/presentation/idempotency.ts`; contracts; `test/e2e/recitation.e2e-spec.ts`

**Interfaces:**
- Consumes: `MushafIndex` (Task 4), `AccessPolicy` (Tasks 8/11), `EditWindow` + `Revision` (Task 14), `NotificationOutbox` (Task 14 port).
- Produces:
  - `model Recitation { id, idempotencyKey String @unique, studentId, circleId, mosqueId, sessionId?, recordedBy, recordedAt, updatedAt, fromSurah, fromAyah, toSurah, toAyah, fromGlobal Int, toGlobal Int, grade, note String? }`
  - `model Mistake { id, recitationId, surah, ayah, word, type }` — unique `(recitationId, surah, ayah, word)`.
  - `Recitation.create({ range, grade, note, mistakes }, mushaf)` validates: `assertRange`; each mistake `assertWord` and `inRange` (`MISTAKE_OUTSIDE_RANGE`); no duplicate word (`DUPLICATE_MISTAKE`); note ≤ 1000 chars.
  - `POST /students/:id/recitations { idempotencyKey: uuid, from, to, grade, note?, mistakes: { surah, ayah, word, type }[], sessionId? }` → 201 recitation. `assertCanTeach` on the student's current circle. Same `idempotencyKey` → 200 with the original recitation, no new outbox event. Enqueues `RECITATION_RECORDED`.
  - `GET /recitations/:id` → recitation with mistakes and `pages: number[]` (from `pagesOf`); `canViewRecord`.
  - `GET /students/:id/recitations?cursor&limit=20` → newest first, filtered by `canViewRecord`.
  - `PUT /recitations/:id { from, to, grade, note?, mistakes }` → full replacement, `EditWindow`, `Revision`, no notification.
  - Port for Task 16 and Task 18: `RecitationReader { passingRanges(studentId): Promise<AyahRange[]>; lastRecitationAt(studentId): Promise<Date | null> }` exported from `recitation/index.ts`.
- [ ] **Step 1: Failing tests** (domain unit + e2e)

```ts
it('rejects 78:10 → 78:1 with INVALID_RANGE', () => {});
it('rejects 2:287 with INVALID_AYAH', () => {});
it('rejects a mistake on 79:1:1 when range is 78:1–78:40 with MISTAKE_OUTSIDE_RANGE', () => {});
it('rejects two mistakes on the same word with DUPLICATE_MISTAKE', () => {});
it('accepts a range crossing surahs 113:1 → 114:6', () => {});
it('same idempotencyKey twice → one row, one outbox event, second call 200 with same id', () => {});
it('guardian of another child → 403 on GET', () => {});
it('old mosque manager after transfer: 200 on old recitation, 403 on new one', () => {}); // from Task 12
it('teacher corrects within 24h → 200 + revision; after 24h → 403 EDIT_WINDOW_CLOSED', () => {});
it('correction does not enqueue a notification', () => {});
```

- [ ] **Step 2–4:** FAIL, implement, PASS.
- [ ] **Step 5:** Commit: `feat(recitation): submit, view, correct recitations with mistakes`.

---

### Task 16: Progress

**Files:**
- Create: `modules/progress/domain/progress-calculator.ts` + spec; `application/get-progress.use-case.ts`; `presentation/progress.controller.ts`; contracts; e2e

**Interfaces:**
- Consumes: `MushafIndex`; passing recitation ranges (`grade !== 'REPEAT'`) via `RecitationReader.passingRanges(studentId)`; `PaperHistoryReader.activeRanges(studentId)`.
- Produces:
  - `calculateProgress(ranges: AyahRange[], mushaf: MushafIndex): { memorizedWords: number; totalWords: number; percent: number /* one decimal */; pages: ('FULL'|'PARTIAL'|'NONE')[] /* length 604, index 0 = page 1 */; surahs: { surah: number; status: 'FULL'|'PARTIAL'|'NONE' }[] }` — a word counts as memorized when its ayah lies in any range; page/surah status from its words.
  - `GET /students/:id/progress` (`assertCanViewStudent`) → the above plus `sources: { app: number; paper: number }` (memorized-word counts by source, overlaps counted once in total).
- [ ] **Step 1: Failing tests**

```ts
it('empty → 0%, all NONE', () => {});
it('juz 30 from paper → pages 582..604 FULL, surah 78..114 FULL', () => {});
it('REPEAT recitation does not count', () => { /* use-case level */ });
it('overlapping ranges are not double counted', () => {});
it('78:1–78:20 makes page 582 PARTIAL or FULL according to the words on it, 583 NONE', () => {});
```

- [ ] **Step 2–4:** FAIL, implement, PASS.
- [ ] **Step 5:** Commit: `feat(progress): memorization progress by word, page, surah`.

---

### Task 17: Notifications (outbox + FCM)

**Files:**
- Create: `modules/notifications/{domain/notification-text.ts, application/{outbox-dispatcher,register-device}.ts, infrastructure/{prisma-outbox,fcm.sender}.ts, presentation/devices.controller.ts}` + specs; migration adding `DeviceToken`, `OutboxEvent`; e2e

**Interfaces:**
- Consumes: `NotificationOutbox` port from Task 14 (replace the no-op adapter).
- Produces:
  - `model DeviceToken { id, accountId, token @unique, platform ('ANDROID'|'IOS'), lastSeenAt }`
  - `model OutboxEvent { id, type ('RECITATION_RECORDED'|'ABSENCE_RECORDED'), payload Json, createdAt, sentAt?, attempts Int @default(0), lastError? }` — enqueued inside the same transaction as the business write.
  - `POST /me/devices { token, platform }` (upsert), `DELETE /me/devices/:token`.
  - `OutboxDispatcher.tick()` every 10 s: up to 100 unsent events, recipients = active guardians of the student with device tokens, send via `NotificationSender` port; on success set `sentAt`; on failure `attempts++`, give up after 10; FCM "unregistered" errors delete that device token row (device tokens are not business records).
  - Exact Arabic text (`notification-text.ts`):
    - Recitation: title `تسميع جديد لـ {studentName}`, body `{fromSurahName} {fromAyah} إلى {toSurahName} {toAyah}، التقييم: {GRADE_LABEL_AR[grade]}`
    - Absence: title `غياب {studentName}`, body `سُجّل غياب {studentName} عن حلقة {circleName} بتاريخ {date}`
  - FCM data payload: `{ type, studentId, recitationId? , sessionId? }` for deep links.
- [ ] **Step 1:** Failing tests: text formatting for both events with exact strings; dispatcher sends one message per device of each active guardian (fake sender); removed guardian receives nothing; failure increments attempts and retries next tick; transaction rollback leaves no outbox row.
- [ ] **Step 2–4:** FAIL, implement, PASS. `FcmSender` reads `FIREBASE_SERVICE_ACCOUNT_JSON`; when unset, the app logs a warning and uses a logging sender.
- [ ] **Step 5:** Commit: `feat(notifications): outbox and FCM delivery`.

---

### Task 18: Manager dashboard and "needs attention"

**Files:**
- Create: `modules/dashboard/{domain/attention-rules.ts, application/{mosque-overview,needs-attention}.query.ts, presentation/dashboard.controller.ts}` + specs; contracts; e2e

**Interfaces:**
- Produces:
  - `GET /mosques/:id/overview?month=YYYY-MM` (default current Damascus month, manager only) → `{ month, circles: { circleId, name, teacherName, studentCount, attendanceRate: number | null /* (PRESENT+LATE)/all records, month */, pagesRecited: number /* distinct (student,page) pairs touched by passing recitations recorded this month */ }[] }`
  - `GET /mosques/:id/attention` → `{ studentsWithoutRecitation: { studentId, name, circleName, lastRecitationAt: string | null }[], frequentAbsences: { studentId, name, circleName, absences: number }[], missedSessions: { circleId, name, date }[] }`
  - Rules (constants in `attention-rules.ts`): no recitation for ≥ 14 days, measured from `max(lastRecitationAt, enrollmentStartedAt)`; ≥ 3 `ABSENT` in the last 30 days; a scheduled weekday in the last 7 days, excluding today, with no session for an active circle created before that date.
- [ ] **Step 1: Failing tests**

```ts
it('student enrolled 5 days ago with no recitation is not flagged', () => {});
it('student whose last recitation was 15 days ago is flagged', () => {});
it('3 absences in 30 days flagged, 2 not', () => {});
it('circle scheduled yesterday with no session is flagged; today is not', () => {});
it('month boundary uses Damascus time: recitation at 2026-10-31T22:30Z counts for November', () => {});
it('attendanceRate is null when there are no records', () => {});
```

- [ ] **Step 2–4:** FAIL, implement, PASS.
- [ ] **Step 5:** Commit: `feat(dashboard): mosque overview and needs-attention`.

---

### Task 19: OpenAPI, contracts package, end-to-end journey

**Files:**
- Create: `apps/api/src/openapi.ts` (writes `apps/api/openapi.json`), `packages/contracts/src/index.ts` exports; `test/e2e/journey.e2e-spec.ts`; `apps/api/README.md` (env vars, running, scripts)

**Interfaces:**
- Produces: `pnpm --filter api openapi` → `apps/api/openapi.json` (committed; Plan 2 generates the Dart client from it). Env vars documented: `DATABASE_URL`, `JWT_SECRET`, `INVITE_PEPPER`, `APP_DOWNLOAD_URL`, `FIREBASE_SERVICE_ACCOUNT_JSON`, `PORT`.
- [ ] **Step 1: Write the journey test** (one test, real HTTP only): admin creates mosque → manager redeems → creates circle with teacher → teacher redeems → teacher adds student with two guardians → guardian redeems → paper history juz 30 → open today's session, mark present → submit recitation 78:1–78:40 with one `FORGOT` mistake → guardian sees it, progress > 0, outbox has one `RECITATION_RECORDED` → manager overview shows the circle with `pagesRecited ≥ 1`.
- [ ] **Step 2:** Run, fix any gaps (each fix gets its own unit test in the owning module).
- [ ] **Step 3:** Run the full gate: `pnpm typecheck && pnpm lint && pnpm lint:arch && pnpm test && pnpm test:e2e && pnpm --filter api openapi`. Expected: all pass, `openapi.json` regenerated without diff on a second run.
- [ ] **Step 4:** Commit: `feat(api): openapi document and end-to-end journey`.
