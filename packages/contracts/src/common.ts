import { z } from 'zod';

/** A phone number as typed by a person; the API parses it (default region SY) → INVALID_PHONE. */
export const phoneSchema = z.string().min(1).max(32);

/** A person's display name: trimmed, 1–120 characters (the API domain enforces the same rule). */
export const personNameSchema = z.string().trim().min(1).max(120);

/** An invite code ready to send from the sender's phone via the wa.me link. */
export const issuedInviteSchema = z.object({
  code: z.string(),
  expiresAt: z.string(),
  whatsappUrl: z.string(),
  message: z.string(),
});
export type IssuedInviteResponse = z.infer<typeof issuedInviteSchema>;

/**
 * Set instead of an invite when the account has no password but also holds roles outside the
 * actor's mosque (or is a platform admin): the role is given, no code is handed out, and the
 * account's existing invite stays valid. The platform admin can still issue one
 * (POST /admin/accounts/:accountId/invite).
 */
export const inviteWithheldSchema = z.literal(true);

/** A reissue endpoint's answer when the invite is withheld (see `inviteWithheldSchema`). */
export const inviteWithheldResponseSchema = z.object({ inviteWithheld: inviteWithheldSchema });
export type InviteWithheldResponse = z.infer<typeof inviteWithheldResponseSchema>;

/**
 * Explicit mosque-level reissue endpoints: a fresh invite, or `{ inviteWithheld: true }`, for an
 * account that has no password yet. One with a password gets 409 ACCOUNT_ALREADY_ACTIVE: only
 * the platform admin resets passwords.
 */
export const reissuedInviteResponseSchema = z.union([
  issuedInviteSchema,
  inviteWithheldResponseSchema,
]);
export type ReissuedInviteResponse = z.infer<typeof reissuedInviteResponseSchema>;

/**
 * The body of every error response. `code` is a stable SCREAMING_SNAKE identifier the apps map
 * to Arabic (e.g. VALIDATION_FAILED, NOT_ALLOWED); `message` is English, for developers only.
 */
export const errorResponseSchema = z.object({
  error: z.object({ code: z.string(), message: z.string() }),
});
export type ErrorResponse = z.infer<typeof errorResponseSchema>;
