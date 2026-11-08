import { Injectable } from '@nestjs/common';
import type { AuthenticatedRequest } from '../../../shared/presentation/auth.guard';
import {
  ScopedThrottlerGuard,
  THROTTLER,
} from '../../../shared/presentation/scoped-throttler.guard';

/**
 * POST /me/password per signed-in account (AUTH_PHONE_THROTTLE_LIMIT a minute): bounds guessing
 * of the current password with a stolen access token. Runs after the global AuthGuard, which
 * sets the actor; without one the request is refused there, so it is not counted here.
 */
@Injectable()
export class PasswordChangeThrottlerGuard extends ScopedThrottlerGuard {
  protected readonly throttler = THROTTLER.person;
  protected readonly scope = 'password-change';

  protected trackerOf(req: AuthenticatedRequest): Promise<string | null> {
    return Promise.resolve(req.actor?.accountId ?? null);
  }
}
