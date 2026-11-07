import { z } from 'zod';

// Password length policy (min 8) is enforced by the API domain so it returns PASSWORD_TOO_SHORT.
const password = z.string().max(128);

export const changePasswordRequestSchema = z.object({
  currentPassword: password,
  newPassword: password,
});
export type ChangePasswordRequest = z.infer<typeof changePasswordRequestSchema>;

export const roleSchema = z.discriminatedUnion('role', [
  z.object({ role: z.literal('ADMIN') }),
  z.object({ role: z.literal('MANAGER'), mosqueId: z.string(), mosqueName: z.string() }),
  z.object({
    role: z.literal('TEACHER'),
    circleId: z.string(),
    circleName: z.string(),
    mosqueId: z.string(),
    mosqueName: z.string(),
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

export const meResponseSchema = z.object({
  accountId: z.string(),
  phone: z.string(),
  roles: z.array(roleSchema),
});
export type MeResponse = z.infer<typeof meResponseSchema>;
