import { FixedClock } from '../../../../test/support/fixed-clock';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import {
  Guardianship,
  MAX_GUARDIANS,
  assertCanAddGuardian,
  assertCanRemoveGuardian,
  parseGuardianPhones,
} from './guardianship';

const clock = new FixedClock(new Date('2026-11-07T10:00:00Z'));

describe('Guardianship', () => {
  it('is added active and removed once, keeping the first removal time', () => {
    const g = Guardianship.add({ studentId: 's', accountId: 'a', addedBy: 't' }, clock);
    expect(g.toProps()).toMatchObject({
      studentId: 's',
      accountId: 'a',
      addedBy: 't',
      addedAt: clock.now(),
      removedAt: null,
    });
    expect(g.isActive).toBe(true);
    g.remove(clock);
    g.remove(new FixedClock(new Date('2027-01-01T00:00:00Z')));
    expect(g.isActive).toBe(false);
    expect(g.removedAt).toEqual(clock.now());
  });
});

describe('parseGuardianPhones', () => {
  it('normalizes to E.164 and collapses duplicates written differently, keeping order', () => {
    const phones = parseGuardianPhones(['0944 123 456', '+963 944 123 456', '00963944123457']);
    expect(phones.map((p) => p.e164)).toEqual(['+963944123456', '+963944123457']);
  });

  it('accepts up to four distinct numbers, even when more were sent with duplicates', () => {
    const four = ['+963944000001', '+963944000002', '+963944000003', '+963944000004'];
    expect(parseGuardianPhones([...four, '0944000001'])).toHaveLength(MAX_GUARDIANS);
  });

  it('rejects five distinct numbers with TOO_MANY_GUARDIANS', () => {
    const five = [1, 2, 3, 4, 5].map((n) => `+96394400000${n}`);
    expect(() => parseGuardianPhones(five)).toThrow(
      expect.objectContaining({ code: 'TOO_MANY_GUARDIANS', kind: 'validation' }),
    );
  });

  it('rejects an empty list with GUARDIAN_REQUIRED and a bad number with INVALID_PHONE', () => {
    expect(() => parseGuardianPhones([])).toThrow(
      expect.objectContaining({ code: 'GUARDIAN_REQUIRED', kind: 'validation' }),
    );
    expect(() => parseGuardianPhones(['+963944000001', '12345'])).toThrow(
      expect.objectContaining({ code: 'INVALID_PHONE' }),
    );
  });

  it('returns PhoneNumber values', () => {
    expect(parseGuardianPhones(['+963944000001'])[0]).toBeInstanceOf(PhoneNumber);
  });
});

describe('guardian count rules', () => {
  it('allows adding while under four active guardians', () => {
    expect(() => assertCanAddGuardian(3)).not.toThrow();
    expect(() => assertCanAddGuardian(4)).toThrow(
      expect.objectContaining({ code: 'TOO_MANY_GUARDIANS' }),
    );
  });

  it('refuses removing the last active guardian with 409 LAST_GUARDIAN', () => {
    expect(() => assertCanRemoveGuardian(2)).not.toThrow();
    expect(() => assertCanRemoveGuardian(1)).toThrow(
      expect.objectContaining({ code: 'LAST_GUARDIAN', kind: 'conflict' }),
    );
  });
});
