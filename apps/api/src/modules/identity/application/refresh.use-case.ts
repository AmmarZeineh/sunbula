import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { DomainError } from '../../../shared/domain/domain-error';
import {
  REFRESH_TOKEN_REPOSITORY,
  type RefreshTokenRepository,
} from './refresh-token.repository.port';
import { hashRefreshToken, TokenIssuer, type TokenPair } from './token-issuer';

type Outcome = TokenPair | 'INVALID' | 'REUSED';

/** Rotates a refresh token; presenting an already-rotated token revokes its whole family. */
@Injectable()
export class RefreshUseCase {
  constructor(
    @Inject(REFRESH_TOKEN_REPOSITORY) private readonly refreshTokens: RefreshTokenRepository,
    @Inject(CLOCK) private readonly clock: Clock,
    private readonly tokens: TokenIssuer,
  ) {}

  async execute(refreshToken: string): Promise<TokenPair> {
    // Outcomes are returned, not thrown, so a family revocation commits before the error.
    const outcome = await this.rotate(hashRefreshToken(refreshToken));
    if (outcome === 'REUSED') {
      throw new DomainError('REFRESH_REUSED', 'Refresh token was already used', 'unauthorized');
    }
    if (outcome === 'INVALID') {
      throw new DomainError('INVALID_REFRESH_TOKEN', 'Invalid refresh token', 'unauthorized');
    }
    return outcome;
  }

  @Transactional()
  private async rotate(tokenHash: string): Promise<Outcome> {
    const now = this.clock.now();
    const token = await this.refreshTokens.findByHash(tokenHash);
    if (!token) return 'INVALID';
    if (token.rotatedAt) {
      await this.refreshTokens.revokeFamily(token.family, now);
      return 'REUSED';
    }
    if (token.revokedAt || token.expiresAt.getTime() <= now.getTime()) return 'INVALID';
    if (!(await this.refreshTokens.markRotated(token.id, now))) {
      await this.refreshTokens.revokeFamily(token.family, now);
      return 'REUSED';
    }
    return this.tokens.issue(token.accountId, token.family);
  }
}
