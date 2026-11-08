import { FixedClock } from '../../../../test/support/fixed-clock';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import {
  Guardianship,
  MAX_GUARDIANS,
  assertCanAddGuardian,
  assertCanRemoveGuardian,
  parseGuardians,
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

const named = (...phones: string[]) => phones.map((phone) => ({ phone, name: 'Fatima' }));

describe('parseGuardians', () => {
  it('normalizes to E.164 and collapses duplicates written differently, first name wins', () => {
    const guardians = parseGuardians([
      { phone: '0944 123 456', name: 'Fatima' },
      { phone: '+963 944 123 456', name: 'Second' },
      { phone: '00963944123457', name: 'Huda' },
    ]);
    expect(guardians.map((g) => [g.phone.e164, g.name])).toEqual([
      ['+963944123456', 'Fatima'],
      ['+963944123457', 'Huda'],
    ]);
  });

  it('accepts up to four distinct numbers, even when more were sent with duplicates', () => {
    const four = ['+963944000001', '+963944000002', '+963944000003', '+963944000004'];
    expect(parseGuardians(named(...four, '0944000001'))).toHaveLength(MAX_GUARDIANS);
  });

  it('rejects five distinct numbers with TOO_MANY_GUARDIANS', () => {
    const five = [1, 2, 3, 4, 5].map((n) => `+96394400000${n}`);
    expect(() => parseGuardians(named(...five))).toThrow(
      expect.objectContaining({ code: 'TOO_MANY_GUARDIANS', kind: 'validation' }),
    );
  });

  it('rejects an empty list with GUARDIAN_REQUIRED and a bad number with INVALID_PHONE', () => {
    expect(() => parseGuardians([])).toThrow(
      expect.objectContaining({ code: 'GUARDIAN_REQUIRED', kind: 'validation' }),
    );
    expect(() => parseGuardians(named('+963944000001', '12345'))).toThrow(
      expect.objectContaining({ code: 'INVALID_PHONE' }),
    );
  });

  it('returns PhoneNumber values', () => {
    expect(parseGuardians(named('+963944000001'))[0]?.phone).toBeInstanceOf(PhoneNumber);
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
