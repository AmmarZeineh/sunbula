import { DomainError } from '../../../shared/domain/domain-error';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { Account, assertPasswordPolicy } from './account';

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
});
