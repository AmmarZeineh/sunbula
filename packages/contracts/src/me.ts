import { z } from 'zod';
import { personNameSchema } from './common';

// Password length policy (min 8) is enforced by the API domain so it returns PASSWORD_TOO_SHORT.
const password = z.string().max(128);

export const changePasswordRequestSchema = z.object({
  currentPassword: password,
  newPassword: password,
});
export type ChangePasswordRequest = z.infer<typeof changePasswordRequestSchema>;

export const roleSchema = z.discriminatedUnion('role', [
  z.object({ role: z.literal('ADMIN') }),
  z.object({
    role: z.literal('MANAGER'),
    mosqueId: z.string(),
    mosqueName: z.string(),
    /** The mosque's ACTIVE circles. */
    activeCircleCount: z.number().int(),
    /** ACTIVE students whose current mosque is this one. */
    activeStudentCount: z.number().int(),
  }),
  z.object({
    role: z.literal('TEACHER'),
    circleId: z.string(),
    circleName: z.string(),
    mosqueId: z.string(),
    mosqueName: z.string(),
    /** The circle's current weekdays, 0=Sunday..6=Saturday, ascending. */
    scheduleDays: z.array(z.number().int()),
  }),
  z.object({
    role: z.literal('GUARDIAN'),
    studentId: z.string(),
    studentName: z.string(),
    /** The student's current (or, when deactivated, last) mosque; null-safe. */
    mosqueName: z.string().nullable(),
  }),
]);
export type Role = z.infer<typeof roleSchema>;

/** `fullName` is null until someone names the account. */
export const meResponseSchema = z.object({
  accountId: z.string(),
  phone: z.string(),
  fullName: z.string().nullable(),
  roles: z.array(roleSchema),
});
export type MeResponse = z.infer<typeof meResponseSchema>;

/** PATCH /me: the owner renames their account; responds with the /me body. */
export const updateMeRequestSchema = z.object({ fullName: personNameSchema });
export type UpdateMeRequest = z.infer<typeof updateMeRequestSchema>;
