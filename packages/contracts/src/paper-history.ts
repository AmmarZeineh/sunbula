import { z } from 'zod';

/** Pre-app memorization is recorded per whole juz (1–30) or surah (1–114). */
export const paperHistoryKindSchema = z.enum(['JUZ', 'SURAH']);
export type PaperHistoryKind = z.infer<typeof paperHistoryKindSchema>;

export const PAPER_HISTORY_MAX_ENTRIES = 30;

/**
 * `number` is only checked to be an integer here; the API answers 400 INVALID_JUZ or
 * INVALID_SURAH when no such juz or surah exists.
 */
export const paperHistoryItemSchema = z.object({
  kind: paperHistoryKindSchema,
  number: z.number().int(),
});
export type PaperHistoryItem = z.infer<typeof paperHistoryItemSchema>;

/**
 * POST /students/:id/paper-history. Idempotent: an item that already has an active entry, or
 * repeats an earlier item of the request, adds nothing.
 */
export const createPaperHistoryRequestSchema = z.object({
  entries: z.array(paperHistoryItemSchema).min(1).max(PAPER_HISTORY_MAX_ENTRIES),
});
export type CreatePaperHistoryRequest = z.infer<typeof createPaperHistoryRequestSchema>;

export const paperHistoryEntryIdParamsSchema = z.object({ entryId: z.uuid() });
export type PaperHistoryEntryIdParams = z.infer<typeof paperHistoryEntryIdParamsSchema>;

export const paperHistoryEntryStatusSchema = z.enum(['ACTIVE', 'REVOKED']);
export type PaperHistoryEntryStatus = z.infer<typeof paperHistoryEntryStatusSchema>;

/**
 * One recorded juz or surah. `mosqueId` is the student's mosque when it was entered. A REVOKED
 * entry no longer counts as memorized; it stays in the history with revokedAt and revokedBy.
 */
export const paperHistoryEntrySchema = z.object({
  id: z.string(),
  studentId: z.string(),
  mosqueId: z.string(),
  kind: paperHistoryKindSchema,
  number: z.number().int(),
  status: paperHistoryEntryStatusSchema,
  enteredBy: z.string(),
  enteredAt: z.string(),
  revokedAt: z.string().nullable(),
  revokedBy: z.string().nullable(),
});
export type PaperHistoryEntryResponse = z.infer<typeof paperHistoryEntrySchema>;

/**
 * POST /students/:id/paper-history: the active entry for each distinct requested item, in
 * request order, whether it was created now or already existed.
 */
export const createPaperHistoryResponseSchema = z.object({
  entries: z.array(paperHistoryEntrySchema),
});
export type CreatePaperHistoryResponse = z.infer<typeof createPaperHistoryResponseSchema>;

/**
 * GET /students/:id/paper-history: every entry the actor may see (active and revoked), oldest
 * first. A former mosque's manager sees only the entries made in that mosque.
 */
export const paperHistoryListSchema = z.array(paperHistoryEntrySchema);
export type PaperHistoryListResponse = z.infer<typeof paperHistoryListSchema>;
