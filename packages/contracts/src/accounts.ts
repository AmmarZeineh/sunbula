import { z } from 'zod';
import { phoneSchema } from './common';
import { roleSchema } from './me';

/** GET /admin/accounts?phone=: any format of the number (default region SY). */
export const accountLookupQuerySchema = z.object({ phone: phoneSchema });
export type AccountLookupQuery = z.infer<typeof accountLookupQuerySchema>;

export const accountIdParamsSchema = z.object({ accountId: z.uuid() });
export type AccountIdParams = z.infer<typeof accountIdParamsSchema>;

/**
 * What the platform admin sees of an account (404 ACCOUNT_NOT_FOUND when nobody has the
 * number). `hasPassword` is false until the owner redeems an invite; `roles` are listed as by
 * GET /me (only roles in active mosques and circles). An `ADMIN` role means
 * POST /admin/accounts/:accountId/invite refuses the account.
 */
export const adminAccountSchema = z.object({
  accountId: z.string(),
  phone: z.string(),
  fullName: z.string().nullable(),
  hasPassword: z.boolean(),
  roles: z.array(roleSchema),
});
export type AdminAccountResponse = z.infer<typeof adminAccountSchema>;
