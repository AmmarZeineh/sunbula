import { z } from 'zod';

/** A phone number as typed by a person; the API parses it (default region SY) → INVALID_PHONE. */
export const phoneSchema = z.string().min(1).max(32);

/** An invite code ready to send from the sender's phone via the wa.me link. */
export const issuedInviteSchema = z.object({
  code: z.string(),
  expiresAt: z.string(),
  whatsappUrl: z.string(),
  message: z.string(),
});
export type IssuedInviteResponse = z.infer<typeof issuedInviteSchema>;
