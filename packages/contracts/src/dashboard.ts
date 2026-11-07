import { z } from 'zod';
import { localMonthSchema } from './attendance';

/** `?month=YYYY-MM` (Asia/Damascus); the current local month when absent. */
export const mosqueOverviewQuerySchema = z.object({ month: localMonthSchema.optional() });
export type MosqueOverviewQuery = z.infer<typeof mosqueOverviewQuerySchema>;

/**
 * One active circle in the month. `teacherName` is null while the teacher's account has no
 * name; `teacherPhone` is E.164. `attendanceRate` is (PRESENT + LATE) / all records of the month's sessions, a
 * fraction in [0, 1], null without records. `pagesRecited` counts distinct (student, page)
 * pairs touched by recitations not graded REPEAT recorded in the month.
 */
export const circleOverviewSchema = z.object({
  circleId: z.string(),
  name: z.string(),
  teacherName: z.string().nullable(),
  teacherPhone: z.string(),
  studentCount: z.number().int(),
  attendanceRate: z.number().nullable(),
  pagesRecited: z.number().int(),
});
export type CircleOverview = z.infer<typeof circleOverviewSchema>;

/** GET /mosques/:id/overview?month=YYYY-MM (manager of the mosque only). */
export const mosqueOverviewSchema = z.object({
  month: localMonthSchema,
  circles: z.array(circleOverviewSchema),
});
export type MosqueOverview = z.infer<typeof mosqueOverviewSchema>;

/**
 * GET /mosques/:id/attention (manager of the mosque only), over the mosque's current active
 * students and active circles, counting only records made in this mosque:
 * - studentsWithoutRecitation: 14+ local days since the later of the last recitation and the
 *   current enrollment's start; oldest `lastRecitationAt` first (never recited first).
 * - frequentAbsences: 3+ ABSENT records in the last 30 local days, today included; most first.
 * - missedSessions: scheduled days in the last 7 local days, today excluded, after the circle
 *   was created, with no session; newest `date` (YYYY-MM-DD) first.
 */
export const needsAttentionSchema = z.object({
  studentsWithoutRecitation: z.array(
    z.object({
      studentId: z.string(),
      name: z.string(),
      circleName: z.string(),
      lastRecitationAt: z.string().nullable(),
    }),
  ),
  frequentAbsences: z.array(
    z.object({
      studentId: z.string(),
      name: z.string(),
      circleName: z.string(),
      absences: z.number().int(),
    }),
  ),
  missedSessions: z.array(z.object({ circleId: z.string(), name: z.string(), date: z.string() })),
});
export type NeedsAttention = z.infer<typeof needsAttentionSchema>;
