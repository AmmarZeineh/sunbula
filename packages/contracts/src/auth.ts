import { z } from 'zod';
import { phoneSchema as phone } from './common';

// Password length policy (min 8) is enforced by the API domain so it returns PASSWORD_TOO_SHORT;
// the max bounds hashing cost.
const password = z.string().max(128);
const refreshToken = z.string().min(1).max(256);

export const redeemInviteRequestSchema = z.object({
  phone,
  code: z.string().min(1).max(32),
  password,
});
export type RedeemInviteRequest = z.infer<typeof redeemInviteRequestSchema>;

export const loginRequestSchema = z.object({ phone, password });
export type LoginRequest = z.infer<typeof loginRequestSchema>;

export const refreshRequestSchema = z.object({ refreshToken });
export type RefreshRequest = z.infer<typeof refreshRequestSchema>;

export const logoutRequestSchema = z.object({ refreshToken });
export type LogoutRequest = z.infer<typeof logoutRequestSchema>;

export const tokenPairResponseSchema = z.object({
  accessToken: z.string(),
  refreshToken: z.string(),
});
export type TokenPairResponse = z.infer<typeof tokenPairResponseSchema>;
