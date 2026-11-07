import { Injectable, type ExecutionContext } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import { DomainError } from '../../../shared/domain/domain-error';
import type { AuthenticatedRequest } from '../../../shared/presentation/auth.guard';

/**
 * Bounds guessing of transfer codes: the auth throttle's budget (same limit per minute), kept
 * per signed-in account rather than per IP, since only a mosque manager can try codes.
 * Runs after the global AuthGuard, which sets the actor.
 */
@Injectable()
export class TransferThrottlerGuard extends ThrottlerGuard {
  protected override getTracker(req: AuthenticatedRequest): Promise<string> {
    return Promise.resolve(req.actor?.accountId ?? req.ip ?? 'unknown');
  }

  protected override generateKey(
    _context: ExecutionContext,
    tracker: string,
    name: string,
  ): string {
    return `transfer-redeem:${name}:${tracker}`;
  }

  protected override throwThrottlingException(): Promise<void> {
    throw new DomainError(
      'TOO_MANY_REQUESTS',
      'Too many requests, try again later',
      'rate_limited',
    );
  }
}
