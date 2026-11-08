import { Injectable } from '@nestjs/common';
import { DomainError } from '../../../shared/domain/domain-error';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import type { AuthenticatedRequest } from '../../../shared/presentation/auth.guard';
import {
  ScopedThrottlerGuard,
  THROTTLER,
} from '../../../shared/presentation/scoped-throttler.guard';

/**
 * The number a login or redeem request is for, as counted per phone: E.164, so every format of
 * one number shares a budget; an unparseable one counts as typed (the request fails anyway).
 * Null when the body has no phone (refused by validation, so nothing is attempted).
 */
export function phoneTrackerOf(body: unknown): string | null {
  const phone = (body as { phone?: unknown } | null | undefined)?.phone;
  if (typeof phone !== 'string') return null;
  try {
    return PhoneNumber.parse(phone).e164;
  } catch (error) {
    if (error instanceof DomainError) return phone.trim();
    throw error;
  }
}

/**
 * One budget per phone number shared by POST /auth/login and /auth/redeem
 * (AUTH_PHONE_THROTTLE_LIMIT a minute), whichever IPs the attempts come from: bounds password
 * and invite code guessing against one account from many addresses.
 */
@Injectable()
export class PhoneThrottlerGuard extends ScopedThrottlerGuard {
  protected readonly throttler = THROTTLER.person;
  protected readonly scope = 'auth-phone';

  protected trackerOf(req: AuthenticatedRequest): Promise<string | null> {
    return Promise.resolve(phoneTrackerOf(req.body));
  }
}
