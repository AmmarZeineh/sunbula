import { Injectable } from '@nestjs/common';
import type { AuthenticatedRequest } from '../../../shared/presentation/auth.guard';
import {
  ScopedThrottlerGuard,
  THROTTLER,
} from '../../../shared/presentation/scoped-throttler.guard';

/**
 * Bounds guessing of transfer codes: the auth throttle's budget (AUTH_THROTTLE_LIMIT a minute),
 * kept per signed-in account rather than per IP, since only a mosque manager can try codes.
 * Runs after the global AuthGuard, which sets the actor.
 */
@Injectable()
export class TransferThrottlerGuard extends ScopedThrottlerGuard {
  protected readonly throttler = THROTTLER.auth;
  protected readonly scope = 'transfer-redeem';

  protected trackerOf(req: AuthenticatedRequest): Promise<string> {
    return Promise.resolve(req.actor?.accountId ?? req.ip ?? 'unknown');
  }
}
