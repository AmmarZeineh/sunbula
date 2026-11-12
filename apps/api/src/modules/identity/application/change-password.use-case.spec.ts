jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { FixedClock } from '../../../../test/support/fixed-clock';
import {
  FakeHasher,
  InMemoryAccounts,
  InMemoryRefreshTokens,
} from '../../../../test/support/identity-fakes';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { Account } from '../domain/account';
import { ChangePasswordUseCase } from './change-password.use-case';

/** Stores a fresh copy of the account, as another request's committed write would. */
function concurrentWrite(accounts: InMemoryAccounts, id: string, edit: (copy: Account) => void) {
  const stored = accounts.byId.get(id);
  if (!stored) throw new Error('no account');
  const copy = Account.restore({
    id: stored.id,
    phone: stored.phone,
    fullName: stored.fullName,
    passwordHash: stored.passwordHash,
    isPlatformAdmin: stored.isPlatformAdmin,
    isOwnerAdmin: stored.isOwnerAdmin,
    createdAt: stored.createdAt,
  });
  edit(copy);
  accounts.byId.set(id, copy);
}

function setup() {
  const accounts = new InMemoryAccounts();
  const refreshTokens = new InMemoryRefreshTokens();
  const hasher = new FakeHasher();
  const clock = new FixedClock(new Date('2026-11-07T10:00:00Z'));
  const account = accounts.add(PhoneNumber.parse('+963944000001'), 'hashed:old-password');
  void refreshTokens.create({
    id: 't1',
    accountId: account.id,
    family: 'f1',
    tokenHash: 'h1',
    expiresAt: new Date('2026-12-01T00:00:00Z'),
    rotatedAt: null,
    revokedAt: null,
  });
  const useCase = new ChangePasswordUseCase(accounts, refreshTokens, hasher, clock);
  return { accounts, refreshTokens, hasher, clock, account, useCase };
}

describe('ChangePasswordUseCase', () => {
  it('stores the new hash and revokes every refresh token of the account', async () => {
    const { accounts, refreshTokens, clock, account, useCase } = setup();
    await useCase.execute(
      { accountId: account.id },
      { currentPassword: 'old-password', newPassword: 'new-password' },
    );
    expect((await accounts.findById(account.id))?.passwordHash).toBe('hashed:new-password');
    expect(refreshTokens.rows.map((r) => r.revokedAt)).toEqual([clock.now()]);
  });

  it('writes the hash to the account row locked in the transaction, keeping a concurrent rename', async () => {
    const { accounts, hasher, account, useCase } = setup();
    // The owner renames the account on another device while the new password is hashed.
    const hash = hasher.hash.bind(hasher);
    hasher.hash = async (plain) => {
      concurrentWrite(accounts, account.id, (copy) => copy.rename('Renamed'));
      return hash(plain);
    };
    await useCase.execute(
      { accountId: account.id },
      { currentPassword: 'old-password', newPassword: 'new-password' },
    );
    const stored = await accounts.findById(account.id);
    expect(stored?.passwordHash).toBe('hashed:new-password');
    expect(stored?.fullName).toBe('Renamed');
    expect(accounts.lockedIds).toEqual([account.id]);
  });

  it('refuses with INVALID_CREDENTIALS when the password changed after it was checked', async () => {
    const { accounts, refreshTokens, hasher, account, useCase } = setup();
    const hash = hasher.hash.bind(hasher);
    hasher.hash = async (plain) => {
      concurrentWrite(accounts, account.id, (copy) => copy.setPasswordHash('hashed:elsewhere'));
      return hash(plain);
    };
    await expect(
      useCase.execute(
        { accountId: account.id },
        { currentPassword: 'old-password', newPassword: 'new-password' },
      ),
    ).rejects.toMatchObject({ code: 'INVALID_CREDENTIALS' });
    expect((await accounts.findById(account.id))?.passwordHash).toBe('hashed:elsewhere');
    expect(refreshTokens.rows[0]?.revokedAt).toBeNull();
  });

  it('rejects a wrong current password with INVALID_CREDENTIALS and changes nothing', async () => {
    const { accounts, refreshTokens, account, useCase } = setup();
    await expect(
      useCase.execute(
        { accountId: account.id },
        { currentPassword: 'wrong-password', newPassword: 'new-password' },
      ),
    ).rejects.toMatchObject({ code: 'INVALID_CREDENTIALS', kind: 'unauthorized' });
    expect((await accounts.findById(account.id))?.passwordHash).toBe('hashed:old-password');
    expect(refreshTokens.rows[0]?.revokedAt).toBeNull();
  });

  it('rejects a too-short new password with PASSWORD_TOO_SHORT', async () => {
    const { account, useCase } = setup();
    await expect(
      useCase.execute(
        { accountId: account.id },
        { currentPassword: 'old-password', newPassword: 'short' },
      ),
    ).rejects.toMatchObject({ code: 'PASSWORD_TOO_SHORT', kind: 'validation' });
  });

  it('rejects an account without a password with INVALID_CREDENTIALS', async () => {
    const { accounts, useCase } = setup();
    const invited = accounts.add(PhoneNumber.parse('+963944000002'));
    await expect(
      useCase.execute(
        { accountId: invited.id },
        { currentPassword: 'anything-long', newPassword: 'new-password' },
      ),
    ).rejects.toMatchObject({ code: 'INVALID_CREDENTIALS' });
  });
});
