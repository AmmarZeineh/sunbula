import { createHash, randomBytes } from 'node:crypto';
import { Inject, Injectable } from '@nestjs/common';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { newId } from '../../../shared/domain/ids';
import {
  REFRESH_TOKEN_REPOSITORY,
  type RefreshTokenRepository,
} from './refresh-token.repository.port';
import { ACCESS_TOKEN_SERVICE, type AccessTokenService } from './token.port';

const REFRESH_TTL_MS = 90 * 24 * 60 * 60 * 1000;

export interface TokenPair {
  accessToken: string;
  refreshToken: string;
}

/** Refresh tokens are stored only as a sha256 digest. */
export function hashRefreshToken(plain: string): string {
  return createHash('sha256').update(plain).digest('hex');
}

@Injectable()
export class TokenIssuer {
  constructor(
    @Inject(ACCESS_TOKEN_SERVICE) private readonly accessTokens: AccessTokenService,
    @Inject(REFRESH_TOKEN_REPOSITORY) private readonly refreshTokens: RefreshTokenRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  /** Issues an access token and a new refresh token, in a new family unless one is given. */
  async issue(accountId: string, family: string = newId()): Promise<TokenPair> {
    const refreshToken = randomBytes(32).toString('base64url');
    await this.refreshTokens.create({
      id: newId(),
      accountId,
      family,
      tokenHash: hashRefreshToken(refreshToken),
      expiresAt: new Date(this.clock.now().getTime() + REFRESH_TTL_MS),
      rotatedAt: null,
      revokedAt: null,
    });
    return { accessToken: await this.accessTokens.sign(accountId), refreshToken };
  }
}
