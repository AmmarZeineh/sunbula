import { Injectable, type ExecutionContext } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import { DomainError } from '../../../shared/domain/domain-error';

/** One request budget per IP shared by every /auth/* route (not one per route). */
@Injectable()
export class AuthThrottlerGuard extends ThrottlerGuard {
  protected override generateKey(
    _context: ExecutionContext,
    tracker: string,
    name: string,
  ): string {
    return `auth:${name}:${tracker}`;
  }

  protected override throwThrottlingException(): Promise<void> {
    throw new DomainError(
      'TOO_MANY_REQUESTS',
      'Too many requests, try again later',
      'rate_limited',
    );
  }
}
