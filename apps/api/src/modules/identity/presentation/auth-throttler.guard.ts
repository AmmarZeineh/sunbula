import { Injectable } from '@nestjs/common';
import type { AuthenticatedRequest } from '../../../shared/presentation/auth.guard';
import {
  ScopedThrottlerGuard,
  THROTTLER,
} from '../../../shared/presentation/scoped-throttler.guard';

/**
 * One budget per client IP shared by POST /auth/login and /auth/redeem (AUTH_THROTTLE_LIMIT a
 * minute). The client IP is the socket address, or the X-Forwarded-For entry TRUST_PROXY points
 * at when the API runs behind proxies.
 */
@Injectable()
export class AuthThrottlerGuard extends ScopedThrottlerGuard {
  protected readonly throttler = THROTTLER.auth;
  protected readonly scope = 'auth-ip';

  protected trackerOf(req: AuthenticatedRequest): Promise<string> {
    return this.getTracker(req);
  }
}
