import { FixedClock } from '../../../../test/support/fixed-clock';
import { TRANSFER_CODE_VALIDITY_MS, TransferCode } from './transfer-code';

const issuedAt = new Date('2026-11-07T10:00:00Z');
const clock = new FixedClock(issuedAt);
const at = (iso: string) => new FixedClock(new Date(iso));

function issue(): TransferCode {
  return TransferCode.issue({ studentId: 's', codeHash: 'hash', createdBy: 'guardian' }, clock);
}

describe('TransferCode', () => {
  it('is issued open, valid for 7 days', () => {
    const code = issue();
    expect(TRANSFER_CODE_VALIDITY_MS).toBe(7 * 24 * 60 * 60 * 1000);
    expect(code.toProps()).toMatchObject({
      studentId: 's',
      codeHash: 'hash',
      createdBy: 'guardian',
      createdAt: issuedAt,
      expiresAt: new Date('2026-11-14T10:00:00Z'),
      usedAt: null,
      revokedAt: null,
    });
  });

  it('is redeemed once, up to and including its expiry instant', () => {
    const code = issue();
    const last = at('2026-11-14T10:00:00Z');
    code.redeem(last);
    expect(code.usedAt).toEqual(last.now());
    expect(() => code.redeem(last)).toThrow(
      expect.objectContaining({ code: 'TRANSFER_CODE_USED', kind: 'conflict' }),
    );
  });

  it('refuses a redeem after 7 days with 409 TRANSFER_CODE_EXPIRED', () => {
    expect(() => issue().redeem(at('2026-11-14T10:00:00.001Z'))).toThrow(
      expect.objectContaining({ code: 'TRANSFER_CODE_EXPIRED', kind: 'conflict' }),
    );
  });

  it('refuses a revoked code with 409 TRANSFER_CODE_REVOKED, keeping the first revocation', () => {
    const code = issue();
    code.revoke('guardian-1', clock);
    code.revoke('manager-1', at('2026-11-08T00:00:00Z'));
    expect(code.revokedAt).toEqual(issuedAt);
    expect(code.revokedBy).toBe('guardian-1');
    expect(() => code.redeem(clock)).toThrow(
      expect.objectContaining({ code: 'TRANSFER_CODE_REVOKED', kind: 'conflict' }),
    );
  });

  it('round-trips through restore', () => {
    const code = issue();
    expect(TransferCode.restore(code.toProps()).toProps()).toEqual(code.toProps());
  });
});
