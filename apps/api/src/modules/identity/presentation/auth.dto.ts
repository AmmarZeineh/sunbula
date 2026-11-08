import {
  loginRequestSchema,
  logoutRequestSchema,
  redeemInviteRequestSchema,
  refreshRequestSchema,
  tokenPairResponseSchema,
} from 'contracts';
import { createZodDto } from 'nestjs-zod';

export class RedeemInviteDto extends createZodDto(redeemInviteRequestSchema) {}
export class LoginDto extends createZodDto(loginRequestSchema) {}
export class RefreshDto extends createZodDto(refreshRequestSchema) {}
export class LogoutDto extends createZodDto(logoutRequestSchema) {}
export class TokenPairDto extends createZodDto(tokenPairResponseSchema) {}
