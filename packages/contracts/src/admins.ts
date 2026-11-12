import { z } from 'zod';
import { issuedInviteSchema, personNameSchema, phoneSchema } from './common';

/**
 * A platform admin as GET /admin/admins lists it. `isOwner` marks the owner admin, created on
 * the server (cli:create-admin): it can never be removed or given a code from the dashboard.
 * `hasPassword` is false until the admin redeems their invite.
 */
export const adminSchema = z.object({
  accountId: z.string(),
  /** E.164. */
  phone: z.string(),
  fullName: z.string().nullable(),
  hasPassword: z.boolean(),
  isOwner: z.boolean(),
});
export type AdminResponse = z.infer<typeof adminSchema>;

/** `fullName` names the account only if it has no name yet. */
export const addAdminRequestSchema = z.object({ phone: phoneSchema, fullName: personNameSchema });
export type AddAdminRequest = z.infer<typeof addAdminRequestSchema>;

/** `invite` is present only when the account has no password yet. */
export const addAdminResponseSchema = z.object({
  admin: adminSchema,
  invite: issuedInviteSchema.optional(),
});
export type AddAdminResponse = z.infer<typeof addAdminResponseSchema>;
