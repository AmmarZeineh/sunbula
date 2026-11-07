jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { FixedClock } from '../../../../test/support/fixed-clock';
import {
  FakeHasher,
  InMemoryAccounts,
  InMemoryRefreshTokens,
} from '../../../../test/support/identity-fakes';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { ChangePasswordUseCase } from './change-password.use-case';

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
  return { accounts, refreshTokens, clock, account, useCase };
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
