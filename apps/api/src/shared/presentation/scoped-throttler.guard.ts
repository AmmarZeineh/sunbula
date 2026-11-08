import { ThrottlerGuard, type ThrottlerRequest } from '@nestjs/throttler';
import { DomainError } from '../domain/domain-error';
import type { AuthenticatedRequest } from './auth.guard';

/**
 * The ThrottlerModule entries (one minute each, see IdentityModule): `auth` allows
 * AUTH_THROTTLE_LIMIT requests, `person` allows AUTH_PHONE_THROTTLE_LIMIT.
 */
export const THROTTLER = { auth: 'auth', person: 'person' } as const;
export type ThrottlerName = (typeof THROTTLER)[keyof typeof THROTTLER];

/**
 * A rate limit with its own buckets: it counts against one ThrottlerModule entry only, keyed by
 * `scope` and the tracker the subclass derives from the request (an IP, a phone, an account).
 * Guards that share a scope share a budget; different scopes never do. Over the limit: 429
 * TOO_MANY_REQUESTS with the uniform error body.
 */
export abstract class ScopedThrottlerGuard extends ThrottlerGuard {
  /** The ThrottlerModule entry (limit and ttl) this guard counts against. */
  protected abstract readonly throttler: ThrottlerName;
  /** Separates this guard's buckets from those of other guards on the same entry. */
  protected abstract readonly scope: string;

  /** Who the request is counted for; null: the request is not counted. */
  protected abstract trackerOf(req: AuthenticatedRequest): Promise<string | null>;

  protected override async handleRequest(props: ThrottlerRequest): Promise<boolean> {
    if (props.throttler.name !== this.throttler) return true;
    const tracker = await this.trackerOf(
      props.context.switchToHttp().getRequest<AuthenticatedRequest>(),
    );
    if (tracker === null) return true;
    return super.handleRequest({
      ...props,
      getTracker: () => tracker,
      generateKey: (_context, suffix) => `${this.scope}:${suffix}`,
    });
  }

  protected override throwThrottlingException(): Promise<void> {
    throw new DomainError(
      'TOO_MANY_REQUESTS',
      'Too many requests, try again later',
      'rate_limited',
    );
  }
}
