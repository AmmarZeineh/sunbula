import {
  tokenPairResponseSchema,
  type LoginRequest,
  type RedeemInviteRequest,
  type TokenPairResponse,
} from 'contracts';
import { api } from '../../core/api/client';

export function login(body: LoginRequest): Promise<TokenPairResponse> {
  return api('/auth/login', {
    method: 'POST',
    body,
    schema: tokenPairResponseSchema,
    anonymous: true,
  });
}

export function redeemInvite(body: RedeemInviteRequest): Promise<TokenPairResponse> {
  return api('/auth/redeem', {
    method: 'POST',
    body,
    schema: tokenPairResponseSchema,
    anonymous: true,
  });
}
