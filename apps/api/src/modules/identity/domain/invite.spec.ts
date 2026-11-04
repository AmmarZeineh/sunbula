import { FixedClock } from '../../../../test/support/fixed-clock';
import { DomainError } from '../../../shared/domain/domain-error';
import { Invite } from './invite';
import { InviteCode } from './invite-code';

const PEPPER = 'pepper';
const DAY = 24 * 60 * 60 * 1000;

function issue(clock: FixedClock) {
  return Invite.issue('acc-1', 'admin-1', clock, PEPPER);
}

function codeOf(fn: () => void): string | undefined {
  try {
    fn();
  } catch (e) {
    if (e instanceof DomainError) return e.code;
    throw e;
  }
  return undefined;
}

describe('Invite', () => {
  const t0 = new Date('2026-01-01T10:00:00Z');

  it('expires 7 days after issue', () => {
    const clock = new FixedClock(t0);
    const { invite, plainCode } = issue(clock);
    expect(invite.expiresAt).toEqual(new Date(t0.getTime() + 7 * DAY));
    const hash = InviteCode.hash(plainCode, PEPPER);
    clock.set(new Date(t0.getTime() + 7 * DAY + 1000));
    expect(codeOf(() => invite.redeem(hash, clock))).toBe('INVITE_EXPIRED');
  });

  it('redeems with the right code and cannot be used twice', () => {
    const clock = new FixedClock(t0);
    const { invite, plainCode } = issue(clock);
    const hash = InviteCode.hash(plainCode, PEPPER);
    invite.redeem(hash, clock);
    expect(invite.usedAt).toEqual(t0);
    const err = (() => {
      try {
        invite.redeem(hash, clock);
      } catch (e) {
        return e as DomainError;
      }
    })();
    expect(err?.code).toBe('INVITE_USED');
    expect(err?.kind).toBe('conflict');
  });

  it('rejects a wrong code hash', () => {
    const clock = new FixedClock(t0);
    const { invite } = issue(clock);
    expect(codeOf(() => invite.redeem('wrong', clock))).toBe('INVITE_CODE_MISMATCH');
  });

  it('cannot be redeemed after revoke', () => {
    const clock = new FixedClock(t0);
    const { invite, plainCode } = issue(clock);
    invite.revoke(clock);
    expect(codeOf(() => invite.redeem(InviteCode.hash(plainCode, PEPPER), clock))).toBe(
      'INVITE_REVOKED',
    );
  });

  it('locks after 5 failures', () => {
    const clock = new FixedClock(t0);
    const { invite, plainCode } = issue(clock);
    for (let i = 0; i < 5; i++) invite.registerFailure();
    expect(invite.failedAttempts).toBe(5);
    expect(codeOf(() => invite.redeem(InviteCode.hash(plainCode, PEPPER), clock))).toBe(
      'INVITE_LOCKED',
    );
  });
});
