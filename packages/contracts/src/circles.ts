import { z } from 'zod';
import { inviteWithheldSchema, issuedInviteSchema, personNameSchema, phoneSchema } from './common';

/** Trimmed, 1–120 characters (the API domain enforces the same rule). */
export const circleNameSchema = z.string().trim().min(1).max(120);

/** Weekdays 0=Sunday..6=Saturday: at least one, no duplicates. The API stores them sorted. */
export const scheduleDaysSchema = z
  .array(z.int().min(0).max(6))
  .min(1)
  .max(7)
  .refine((days) => new Set(days).size === days.length, { message: 'Days must be distinct' });

export const circleIdParamsSchema = z.object({ id: z.uuid() });
export type CircleIdParams = z.infer<typeof circleIdParamsSchema>;

export const mosqueCirclesParamsSchema = z.object({ mosqueId: z.uuid() });
export type MosqueCirclesParams = z.infer<typeof mosqueCirclesParamsSchema>;

/** Archived circles are left out unless `includeArchived=true`. */
export const listCirclesQuerySchema = z.object({
  includeArchived: z
    .enum(['true', 'false'])
    .optional()
    .transform((v) => v === 'true'),
});
export type ListCirclesQuery = z.infer<typeof listCirclesQuerySchema>;

/** `teacherName` names the teacher's account only if it has no name yet. */
export const createCircleRequestSchema = z.object({
  name: circleNameSchema,
  teacherPhone: phoneSchema,
  teacherName: personNameSchema,
  scheduleDays: scheduleDaysSchema,
});
export type CreateCircleRequest = z.infer<typeof createCircleRequestSchema>;

export const updateCircleRequestSchema = z.object({
  name: circleNameSchema.optional(),
  scheduleDays: scheduleDaysSchema.optional(),
});
export type UpdateCircleRequest = z.infer<typeof updateCircleRequestSchema>;

/** `teacherName` names the teacher's account only if it has no name yet. */
export const assignTeacherRequestSchema = z.object({
  teacherPhone: phoneSchema,
  teacherName: personNameSchema,
});
export type AssignTeacherRequest = z.infer<typeof assignTeacherRequestSchema>;

export const circleStatusSchema = z.enum(['ACTIVE', 'ARCHIVED']);
export type CircleStatus = z.infer<typeof circleStatusSchema>;

/** `teacherPhone` is E.164; `teacherName` is null while the teacher's account has no name. */
export const circleSchema = z.object({
  id: z.string(),
  mosqueId: z.string(),
  name: z.string(),
  teacherAccountId: z.string(),
  teacherPhone: z.string(),
  teacherName: z.string().nullable(),
  scheduleDays: z.array(z.number()),
  status: circleStatusSchema,
  createdAt: z.string(),
  archivedAt: z.string().nullable(),
});
export type CircleResponse = z.infer<typeof circleSchema>;

/**
 * `invite` is present only when the teacher account has no password yet; `inviteWithheld`
 * replaces it when that account holds roles outside this mosque.
 */
export const circleWithInviteResponseSchema = z.object({
  circle: circleSchema,
  invite: issuedInviteSchema.optional(),
  inviteWithheld: inviteWithheldSchema.optional(),
});
export type CircleWithInviteResponse = z.infer<typeof circleWithInviteResponseSchema>;
