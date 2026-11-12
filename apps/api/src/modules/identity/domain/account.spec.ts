import { DomainError } from '../../../shared/domain/domain-error';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { Account, assertPasswordPolicy, normalizePersonName } from './account';

describe('password policy', () => {
  it('password shorter than 8 rejected', () => {
    let err: DomainError | undefined;
    try {
      assertPasswordPolicy('1234567');
    } catch (e) {
      err = e as DomainError;
    }
    expect(err?.code).toBe('PASSWORD_TOO_SHORT');
    expect(err?.kind).toBe('validation');
  });

  it('accepts 8 characters', () => {
    expect(() => assertPasswordPolicy('12345678')).not.toThrow();
  });
});

describe('Account', () => {
  it('setPasswordHash stores the hash', () => {
    const a = Account.create(PhoneNumber.parse('0944123456'));
    expect(a.passwordHash).toBeNull();
    a.setPasswordHash('hash');
    expect(a.passwordHash).toBe('hash');
  });

  it('promoteToPlatformAdmin marks the account as platform admin', () => {
    const a = Account.create(PhoneNumber.parse('0944123456'));
    expect(a.isPlatformAdmin).toBe(false);
    a.promoteToPlatformAdmin();
    expect(a.isPlatformAdmin).toBe(true);
  });

  it('an admin who is not the owner can be demoted', () => {
    const a = Account.create(PhoneNumber.parse('0944123456'));
    a.promoteToPlatformAdmin();
    a.demoteFromPlatformAdmin();
    expect(a.isPlatformAdmin).toBe(false);
  });

  it('the owner admin cannot be demoted', () => {
    const a = Account.create(PhoneNumber.parse('0944123456'));
    a.makeOwnerAdmin();
    expect(a.isPlatformAdmin).toBe(true);
    expect(() => a.demoteFromPlatformAdmin()).toThrow(
      expect.objectContaining({ code: 'OWNER_ADMIN', kind: 'forbidden' }),
    );
    expect(a.isPlatformAdmin).toBe(true);
  });
});

describe('Account name', () => {
  it('a new account has no name', () => {
    expect(Account.create(PhoneNumber.parse('0944123456')).fullName).toBeNull();
  });

  it('rename stores the trimmed name', () => {
    const a = Account.create(PhoneNumber.parse('0944123456'));
    a.rename('  Ahmad Khalil  ');
    expect(a.fullName).toBe('Ahmad Khalil');
  });

  it('accepts 120 characters', () => {
    expect(normalizePersonName('a'.repeat(120))).toHaveLength(120);
  });

  it.each([
    ['empty', ''],
    ['blank', '   '],
    ['121 characters', 'a'.repeat(121)],
  ])('rejects a %s name with INVALID_NAME and keeps the old one', (_label, name) => {
    const a = Account.create(PhoneNumber.parse('0944123456'));
    a.rename('Ahmad');
    expect(() => a.rename(name)).toThrow(
      expect.objectContaining({ code: 'INVALID_NAME', kind: 'validation' }),
    );
    expect(a.fullName).toBe('Ahmad');
  });
});
