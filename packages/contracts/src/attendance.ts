import { z } from 'zod';

export const attendanceStatusSchema = z.enum(['PRESENT', 'ABSENT', 'LATE', 'EXCUSED']);
export type AttendanceStatus = z.infer<typeof attendanceStatusSchema>;

export const sessionKindSchema = z.enum(['SCHEDULED', 'EXTRA']);
export type SessionKind = z.infer<typeof sessionKindSchema>;

/** A calendar date in Asia/Damascus; the API answers 400 INVALID_DATE for e.g. 2026-02-30. */
export const localDateSchema = z.string().regex(/^\d{4}-\d{2}-\d{2}$/);

/** A calendar month in Asia/Damascus. */
export const localMonthSchema = z.string().regex(/^\d{4}-(0[1-9]|1[0-2])$/);

export const sessionIdParamsSchema = z.object({ id: z.uuid() });
export type SessionIdParams = z.infer<typeof sessionIdParamsSchema>;

/**
 * POST /circles/:id/sessions. `date` (or the whole body) may be left out: it defaults to today
 * (Asia/Damascus); only today and the 7 days before it are allowed (400
 * SESSION_DATE_OUT_OF_RANGE). Idempotent per circle and date.
 */
export const openSessionRequestSchema = z.object({ date: localDateSchema.optional() }).default({});
export type OpenSessionRequest = z.infer<typeof openSessionRequestSchema>;

/** `mosqueId` is the circle's mosque. `kind` is SCHEDULED on one of the circle's schedule days. */
export const sessionSchema = z.object({
  id: z.string(),
  circleId: z.string(),
  mosqueId: z.string(),
  date: z.string(),
  kind: sessionKindSchema,
  openedBy: z.string(),
  openedAt: z.string(),
});
export type SessionResponse = z.infer<typeof sessionSchema>;

/** GET /circles/:id/sessions/:date: the circle and a local date (YYYY-MM-DD, Asia/Damascus). */
export const circleSessionDateParamsSchema = z.object({ id: z.uuid(), date: localDateSchema });
export type CircleSessionDateParams = z.infer<typeof circleSessionDateParamsSchema>;

/**
 * GET /circles/:id/sessions?from=&to=: local dates (Asia/Damascus), both ends included; `from`
 * on or before `to` and at most 31 days in all (400 INVALID_DATE_RANGE). The circle's opened
 * sessions in the range, oldest first. The circle's teacher or its mosque's manager; the
 * manager also reads an archived circle (its teacher gets 409 CIRCLE_ARCHIVED).
 */
export const circleSessionsQuerySchema = z.object({ from: localDateSchema, to: localDateSchema });
export type CircleSessionsQuery = z.infer<typeof circleSessionsQuerySchema>;

/**
 * A circle's attendance sheet for one local date (Asia/Damascus): whether the circle meets on
 * that weekday, the date's session if opened, and its students with their status when recorded
 * (absent from the object otherwise).
 * - GET /circles/:id/sessions/today: today's sheet; `students` are the circle's current ones.
 * - GET /circles/:id/sessions/:date: any date's sheet (same access rule as the session list);
 *   `students` were in the circle on that date and either have a record in its session or are
 *   still active in the circle's mosque (whom PUT /sessions/:id/attendance accepts).
 */
export const todaySessionResponseSchema = z.object({
  date: z.string(),
  scheduled: z.boolean(),
  session: sessionSchema.nullable(),
  students: z.array(
    z.object({
      id: z.string(),
      fullName: z.string(),
      status: attendanceStatusSchema.optional(),
    }),
  ),
});
export type TodaySessionResponse = z.infer<typeof todaySessionResponseSchema>;

export const ATTENDANCE_MAX_RECORDS = 200;

/**
 * PUT /sessions/:id/attendance. Each student must have been in the session's circle on its
 * date (400 STUDENT_NOT_IN_CIRCLE); a new record needs an active student (409
 * STUDENT_INACTIVE). Changing a record is a correction (EDIT_WINDOW_CLOSED after 24 hours for
 * its recorder); saving the same status again changes nothing. A student appears at most once.
 */
export const saveAttendanceRequestSchema = z.object({
  records: z
    .array(z.object({ studentId: z.uuid(), status: attendanceStatusSchema }))
    .min(1)
    .max(ATTENDANCE_MAX_RECORDS)
    .refine((records) => new Set(records.map((r) => r.studentId)).size === records.length, {
      message: 'Each student may appear only once',
    }),
});
export type SaveAttendanceRequest = z.infer<typeof saveAttendanceRequestSchema>;

/** `mosqueId` is the session's mosque. recordedBy/recordedAt are the first save. */
export const attendanceRecordSchema = z.object({
  id: z.string(),
  sessionId: z.string(),
  studentId: z.string(),
  mosqueId: z.string(),
  status: attendanceStatusSchema,
  recordedBy: z.string(),
  recordedAt: z.string(),
  updatedAt: z.string(),
});
export type AttendanceRecordResponse = z.infer<typeof attendanceRecordSchema>;

/** PUT /sessions/:id/attendance: the saved record of every requested student, in request order. */
export const saveAttendanceResponseSchema = z.object({ records: z.array(attendanceRecordSchema) });
export type SaveAttendanceResponse = z.infer<typeof saveAttendanceResponseSchema>;

export const studentAttendanceQuerySchema = z.object({ month: localMonthSchema });
export type StudentAttendanceQuery = z.infer<typeof studentAttendanceQuerySchema>;

/**
 * GET /students/:id/attendance?month=YYYY-MM: the student's records of sessions in that local
 * month, by date, as far as the actor may see them (a former mosque's manager only the ones
 * made in that mosque).
 */
export const studentAttendanceEntrySchema = attendanceRecordSchema.extend({
  circleId: z.string(),
  date: z.string(),
  kind: sessionKindSchema,
});
export type StudentAttendanceEntry = z.infer<typeof studentAttendanceEntrySchema>;

export const studentAttendanceListSchema = z.array(studentAttendanceEntrySchema);
export type StudentAttendanceListResponse = z.infer<typeof studentAttendanceListSchema>;
