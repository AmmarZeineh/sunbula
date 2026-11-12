import { z } from 'zod';
import { localDateSchema } from './attendance';

export const gradeSchema = z.enum(['EXCELLENT', 'VERY_GOOD', 'GOOD', 'REPEAT']);
export type Grade = z.infer<typeof gradeSchema>;

export const mistakeTypeSchema = z.enum([
  'FORGOT',
  'DIACRITICS',
  'PRONUNCIATION',
  'HESITATION',
  'TAJWEED',
  'PROMPTED',
]);
export type MistakeType = z.infer<typeof mistakeTypeSchema>;

export const RECITATION_NOTE_MAX_LENGTH = 1000;
export const RECITATION_MAX_MISTAKES = 500;
export const RECITATIONS_PAGE_DEFAULT = 20;
export const RECITATIONS_PAGE_MAX = 50;

/**
 * Only checked to be integers here; the API answers 400 INVALID_AYAH when the mushaf has no
 * such ayah.
 */
export const ayahRefSchema = z.object({ surah: z.number().int(), ayah: z.number().int() });
export type AyahRefBody = z.infer<typeof ayahRefSchema>;

/**
 * `word` is the 1-based position of the word in its ayah (400 INVALID_WORD when the ayah has
 * no such word). A mistake must lie in the recited range (400 MISTAKE_OUTSIDE_RANGE) and a word
 * carries at most one (400 DUPLICATE_MISTAKE).
 */
export const mistakeSchema = z.object({
  surah: z.number().int(),
  ayah: z.number().int(),
  word: z.number().int(),
  type: mistakeTypeSchema,
});
export type MistakeBody = z.infer<typeof mistakeSchema>;

/**
 * What a correction replaces as a whole. `from` must not come after `to` in the mushaf (400
 * INVALID_RANGE); the range may cross surahs. The note is trimmed; a blank one is dropped.
 */
export const recitationContentSchema = z.object({
  from: ayahRefSchema,
  to: ayahRefSchema,
  grade: gradeSchema,
  note: z.string().max(RECITATION_NOTE_MAX_LENGTH).optional(),
  mistakes: z.array(mistakeSchema).max(RECITATION_MAX_MISTAKES),
});

/**
 * POST /students/:id/recitations: the circle's teacher or the mosque's manager records a
 * recitation of an active student (409 STUDENT_INACTIVE). `idempotencyKey` is a fresh UUID per
 * recitation, reused on every retry of it: a retry answers 200 with the first recitation (and
 * notifies no one again); the same key with other content, or for another student, is 409
 * IDEMPOTENCY_KEY_REUSED. `sessionId` must be a session of the student's circle (400
 * SESSION_NOT_IN_CIRCLE). 201 when created.
 *
 * A recitation recorded in class and sent later (the offline queue) gives `recordedAt`, and may
 * name its session by `sessionDate` instead of `sessionId` (both: 400 SESSION_REF_CONFLICT):
 * - `recordedAt`, ISO-8601: when it was recorded; no lower bound, at most 5 minutes ahead of
 *   the server (400 RECORDED_AT_IN_FUTURE). The 24-hour correction window counts from it.
 * - `sessionDate`, a local date (Asia/Damascus) up to today (400 SESSION_DATE_IN_FUTURE) that
 *   `recordedAt` (default: now) is not before (400 RECORDED_AT_BEFORE_DATE): the session of
 *   the student's circle at `recordedAt` on that date, opened if missing.
 * With either, the recitation is judged at `recordedAt`: the student's circle then (400
 * STUDENT_NOT_IN_CIRCLE when the student was in none; a move or deactivation since does not
 * matter), whose teacher the actor was then or whose mosque the actor manages now (403
 * NOT_ALLOWED); at arrival that circle must be active (409 CIRCLE_ARCHIVED) and its mosque not
 * deactivated (409 MOSQUE_DEACTIVATED). Guardians are notified when it arrives. A retry by the
 * recitation's own recorder is answered (200) before these checks, so it replays even after the
 * circle was archived or the mosque deactivated.
 */
export const submitRecitationRequestSchema = recitationContentSchema.extend({
  idempotencyKey: z.uuid(),
  sessionId: z.uuid().optional(),
  sessionDate: localDateSchema.optional(),
  recordedAt: z.iso.datetime({ offset: true }).optional(),
});
export type SubmitRecitationRequest = z.infer<typeof submitRecitationRequestSchema>;

/**
 * PUT /recitations/:id: replaces range, grade, note and mistakes. Its recorder may correct it
 * for 24 hours (403 EDIT_WINDOW_CLOSED after), the manager of its mosque at any time. Every
 * change is kept as a revision; a correction notifies no one.
 */
export const correctRecitationRequestSchema = recitationContentSchema;
export type CorrectRecitationRequest = z.infer<typeof correctRecitationRequestSchema>;

export const recitationIdParamsSchema = z.object({ id: z.uuid() });
export type RecitationIdParams = z.infer<typeof recitationIdParamsSchema>;

/**
 * A recitation. `circleId` and `mosqueId` are the student's placement when it was recorded.
 * `pages` are the mushaf pages the range touches, ascending. Mistakes are in mushaf order.
 */
export const recitationSchema = z.object({
  id: z.string(),
  studentId: z.string(),
  circleId: z.string(),
  mosqueId: z.string(),
  sessionId: z.string().nullable(),
  from: ayahRefSchema,
  to: ayahRefSchema,
  grade: gradeSchema,
  note: z.string().nullable(),
  mistakes: z.array(mistakeSchema),
  pages: z.array(z.number().int()),
  recordedBy: z.string(),
  recordedAt: z.string(),
  updatedAt: z.string(),
});
export type RecitationResponse = z.infer<typeof recitationSchema>;

/** GET /students/:id/recitations?cursor&limit: `cursor` is a previous page's nextCursor. */
export const listRecitationsQuerySchema = z.object({
  cursor: z.string().min(1).max(200).optional(),
  limit: z.coerce.number().int().min(1).max(RECITATIONS_PAGE_MAX).default(RECITATIONS_PAGE_DEFAULT),
});
export type ListRecitationsQuery = z.infer<typeof listRecitationsQuerySchema>;

/**
 * The student's recitations, newest first, as far as the actor may see them (a former
 * mosque's manager only the ones made in that mosque). `nextCursor` is null on the last page.
 * An unreadable cursor is 400 INVALID_CURSOR.
 */
export const recitationPageSchema = z.object({
  items: z.array(recitationSchema),
  nextCursor: z.string().nullable(),
});
export type RecitationPageResponse = z.infer<typeof recitationPageSchema>;
