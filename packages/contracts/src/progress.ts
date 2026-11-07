import { z } from 'zod';

export const MUSHAF_PAGE_COUNT = 604;
export const SURAH_COUNT = 114;

/** FULL: every word memorized; PARTIAL: some; NONE: none. */
export const coverageStatusSchema = z.enum(['FULL', 'PARTIAL', 'NONE']);
export type CoverageStatus = z.infer<typeof coverageStatusSchema>;

/**
 * GET /students/:id/progress. A word counts as memorized when its ayah lies in a recitation not
 * graded REPEAT or an active paper-history entry. `percent` is memorizedWords / totalWords,
 * rounded half-up to one decimal. `pages[0]` is page 1. `sources` counts memorized words per
 * source; a word memorized by both counts once in `memorizedWords`. A former mosque's manager
 * gets progress from the records made in that mosque only.
 */
export const studentProgressSchema = z.object({
  memorizedWords: z.number().int(),
  totalWords: z.number().int(),
  percent: z.number(),
  pages: z.array(coverageStatusSchema).length(MUSHAF_PAGE_COUNT),
  surahs: z
    .array(z.object({ surah: z.number().int(), status: coverageStatusSchema }))
    .length(SURAH_COUNT),
  sources: z.object({ app: z.number().int(), paper: z.number().int() }),
});
export type StudentProgress = z.infer<typeof studentProgressSchema>;
