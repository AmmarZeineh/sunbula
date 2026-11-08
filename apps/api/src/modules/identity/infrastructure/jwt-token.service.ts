import { Inject, Injectable } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { unauthenticatedError } from '../../../shared/domain/unauthenticated.error';
import type { AccessTokenService } from '../application/token.port';

export const ACCESS_TOKEN_TTL = '15m';

/** HS256 JWT with `sub = accountId`; issue and verification times follow the injected clock. */
@Injectable()
export class JwtTokenService implements AccessTokenService {
  constructor(
    private readonly jwt: JwtService,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  sign(accountId: string): Promise<string> {
    return this.jwt.signAsync({ sub: accountId, iat: this.nowSeconds() });
  }

  async verify(token: string): Promise<Actor> {
    let payload: { sub?: unknown };
    try {
      payload = await this.jwt.verifyAsync<{ sub?: unknown }>(token, {
        clockTimestamp: this.nowSeconds(),
      });
    } catch {
      throw unauthenticatedError();
    }
    if (typeof payload.sub !== 'string') throw unauthenticatedError();
    return { accountId: payload.sub };
  }

  private nowSeconds(): number {
    return Math.floor(this.clock.now().getTime() / 1000);
  }
}
