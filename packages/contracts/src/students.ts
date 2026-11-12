import { z } from 'zod';
import { inviteWithheldSchema, issuedInviteSchema, personNameSchema, phoneSchema } from './common';

/** Trimmed, 1–120 characters (the API domain enforces the same rule). */
export const studentNameSchema = z.string().trim().min(1).max(120);

/** Boy or girl, for gendered wording ("سمّع" / "سمّعت"). */
export const studentGenderSchema = z.enum(['MALE', 'FEMALE']);
export type StudentGender = z.infer<typeof studentGenderSchema>;

export const studentIdParamsSchema = z.object({ id: z.uuid() });
export type StudentIdParams = z.infer<typeof studentIdParamsSchema>;

export const studentGuardianParamsSchema = z.object({ id: z.uuid(), accountId: z.uuid() });
export type StudentGuardianParams = z.infer<typeof studentGuardianParamsSchema>;

export const circleStudentsParamsSchema = z.object({ circleId: z.uuid() });
export type CircleStudentsParams = z.infer<typeof circleStudentsParamsSchema>;

export const mosqueStudentsParamsSchema = z.object({ mosqueId: z.uuid() });
export type MosqueStudentsParams = z.infer<typeof mosqueStudentsParamsSchema>;

/**
 * A guardian's number and name. The name is kept only for an account that has none yet; an
 * existing name belongs to its owner (who changes it via PATCH /me).
 */
export const guardianInputSchema = z.object({ phone: phoneSchema, name: personNameSchema });
export type GuardianInput = z.infer<typeof guardianInputSchema>;

/**
 * At least one guardian. The API parses each number (INVALID_PHONE), counts the same number
 * written differently once (the first entry's name wins), and accepts at most 4 distinct
 * numbers (TOO_MANY_GUARDIANS).
 *
 * `idempotencyKey` (optional) is a fresh UUID per student, reused on every retry of the
 * request: a retry with the same circle, name, gender and guardians (numbers in any format)
 * answers 200 with the student the first request created and writes nothing; the same key with
 * anything else is 409 IDEMPOTENCY_KEY_REUSED. Invite codes are shown once, so a retry's `invites` list
 * the numbers without codes (reissue one with POST /students/:id/guardians/:accountId/invite).
 * Keys do not expire (as for recitations), but a retry is answered only to an actor who still
 * gets the student's current view (403 NOT_ALLOWED, e.g. its old teacher after a move). 201 when
 * created.
 */
export const createStudentRequestSchema = z.object({
  fullName: studentNameSchema,
  gender: studentGenderSchema,
  guardians: z.array(guardianInputSchema).min(1).max(16),
  idempotencyKey: z.uuid().optional(),
});
export type CreateStudentRequest = z.infer<typeof createStudentRequestSchema>;

/**
 * PATCH /students/:id by the circle's teacher or the mosque's manager: the fields to change, at
 * least one (400 VALIDATION_FAILED for an empty body).
 */
export const updateStudentRequestSchema = z
  .object({ fullName: studentNameSchema.optional(), gender: studentGenderSchema.optional() })
  .refine((body) => body.fullName !== undefined || body.gender !== undefined, {
    message: 'At least one of fullName and gender is required',
  });
export type UpdateStudentRequest = z.infer<typeof updateStudentRequestSchema>;

/** The target circle must be an active circle of the student's current mosque. */
export const moveStudentRequestSchema = z.object({ circleId: z.uuid() });
export type MoveStudentRequest = z.infer<typeof moveStudentRequestSchema>;

/**
 * POST /students/:id/reactivate by the manager of a deactivated student's last mosque: an active
 * circle of that mosque (another mosque takes the student through a transfer code).
 */
export const reactivateStudentRequestSchema = z.object({ circleId: z.uuid() });
export type ReactivateStudentRequest = z.infer<typeof reactivateStudentRequestSchema>;

export const addGuardianRequestSchema = guardianInputSchema;
export type AddGuardianRequest = z.infer<typeof addGuardianRequestSchema>;

export const studentStatusSchema = z.enum(['ACTIVE', 'INACTIVE']);
export type StudentStatus = z.infer<typeof studentStatusSchema>;

/**
 * An INACTIVE student has no current circle and keeps its last mosque. `gender` is null only
 * for students added before genders were recorded (neutral wording).
 */
export const studentSchema = z.object({
  id: z.string(),
  fullName: z.string(),
  gender: studentGenderSchema.nullable(),
  status: studentStatusSchema,
  currentCircleId: z.string().nullable(),
  currentMosqueId: z.string(),
  createdAt: z.string(),
});
export type StudentResponse = z.infer<typeof studentSchema>;

/** An active guardian; `phone` is E.164, `name` null while the account has no name. */
export const guardianSchema = z.object({
  accountId: z.string(),
  phone: z.string(),
  name: z.string().nullable(),
  addedAt: z.string(),
});
export type GuardianResponse = z.infer<typeof guardianSchema>;

/**
 * GET /students/:id for guardians and the student's current manager or teacher, and the answer
 * of POST /students/:id/reactivate. `view` tells it apart from the history view (the OpenAPI
 * discriminator of the GET response).
 */
export const studentDetailSchema = studentSchema.extend({
  view: z.literal('current'),
  guardians: z.array(guardianSchema),
});
export type StudentDetailResponse = z.infer<typeof studentDetailSchema>;

/**
 * GET /students/:id for the manager of a mosque the student only used to attend: who the
 * student is, but not where they are now nor their guardians.
 */
export const studentHistoryViewSchema = studentSchema
  .pick({ id: true, fullName: true, status: true })
  .extend({ view: z.literal('history') });
export type StudentHistoryViewResponse = z.infer<typeof studentHistoryViewSchema>;

/** The full detail, or the history view (no `guardians`, no current placement), by `view`. */
export const getStudentResponseSchema = z.discriminatedUnion('view', [
  studentDetailSchema,
  studentHistoryViewSchema,
]);
export type GetStudentResponse = z.infer<typeof getStudentResponseSchema>;

/**
 * One entry per distinct guardian number (E.164); `invite` only for an account without a
 * password, `inviteWithheld` instead when that account holds roles outside this mosque.
 */
export const guardianInviteSchema = z.object({
  phone: z.string(),
  invite: issuedInviteSchema.optional(),
  inviteWithheld: inviteWithheldSchema.optional(),
});
export type GuardianInviteResponse = z.infer<typeof guardianInviteSchema>;

/** 201: the new student (`replayed: false`), with one entry per distinct guardian number. */
export const createdStudentResponseSchema = z.object({
  replayed: z.literal(false),
  student: studentSchema,
  invites: z.array(guardianInviteSchema),
});
export type CreatedStudentResponse = z.infer<typeof createdStudentResponseSchema>;

/**
 * 200: a retry with the same `idempotencyKey` and request (`replayed: true`): the student the
 * first request created, nothing written. Invite codes are shown only once, so each entry is the
 * guardian's number alone, never `invite` / `inviteWithheld`: the first response's codes stay
 * valid; a lost one is reissued per guardian (POST /students/:id/guardians/:accountId/invite).
 */
export const replayedStudentResponseSchema = z.object({
  replayed: z.literal(true),
  student: studentSchema,
  invites: z.array(z.object({ phone: z.string() })),
});
export type ReplayedStudentResponse = z.infer<typeof replayedStudentResponseSchema>;

/** POST /circles/:circleId/students: the 201 or the 200 body, told apart by `replayed`. */
export const createStudentResponseSchema = z.discriminatedUnion('replayed', [
  createdStudentResponseSchema,
  replayedStudentResponseSchema,
]);
export type CreateStudentResponse = z.infer<typeof createStudentResponseSchema>;

/**
 * `invite` only when the guardian account has no password yet (`inviteWithheld` instead when it
 * holds roles outside this mosque); both omitted when the number already was a guardian.
 */
export const addGuardianResponseSchema = z.object({
  invite: issuedInviteSchema.optional(),
  inviteWithheld: inviteWithheldSchema.optional(),
});
export type AddGuardianResponse = z.infer<typeof addGuardianResponseSchema>;

/**
 * POST /students/:id/transfer-codes by the manager of the student's current mosque only (a
 * deactivated student's last mosque); guardians only view (403 NOT_ALLOWED). While that mosque
 * is deactivated the manager gets 409 MOSQUE_DEACTIVATED and the platform admin issues the code
 * (POST /admin/students/:id/transfer-codes, 409 MOSQUE_ACTIVE for an active mosque). Shown once;
 * valid 7 days, single use. A newer code, or deactivating the student, revokes it (409
 * TRANSFER_CODE_REVOKED on redeem). Redeeming a deactivated student's code reactivates it.
 */
export const transferCodeResponseSchema = z.object({ code: z.string(), expiresAt: z.string() });
export type TransferCodeResponse = z.infer<typeof transferCodeResponseSchema>;

/**
 * GET /admin/mosques/:id/students (platform admin): the students whose current mosque it is,
 * deactivated ones included, sorted by fullName; to pick one for an admin transfer code.
 */
export const adminMosqueStudentSchema = studentSchema.pick({
  id: true,
  fullName: true,
  status: true,
});
export type AdminMosqueStudentResponse = z.infer<typeof adminMosqueStudentSchema>;

export const mosqueTransfersParamsSchema = z.object({ mosqueId: z.uuid() });
export type MosqueTransfersParams = z.infer<typeof mosqueTransfersParamsSchema>;

/**
 * POST /mosques/:mosqueId/transfers by that mosque's manager. The code is matched ignoring
 * case, spaces and dashes; the circle must be an active circle of that mosque.
 */
export const redeemTransferRequestSchema = z.object({
  code: z.string().min(1).max(32),
  circleId: z.uuid(),
});
export type RedeemTransferRequest = z.infer<typeof redeemTransferRequestSchema>;

/** The student, ACTIVE in its new mosque and circle. */
export const redeemTransferResponseSchema = z.object({ student: studentSchema });
export type RedeemTransferResponse = z.infer<typeof redeemTransferResponseSchema>;
