jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { InMemoryAccounts } from '../../../../test/support/identity-fakes';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { UpdateMeUseCase } from './update-me.use-case';

function setup() {
  const accounts = new InMemoryAccounts();
  const account = accounts.add(PhoneNumber.parse('+963944000001'), 'hashed:pw');
  account.rename('Ahmad');
  return { accounts, account, useCase: new UpdateMeUseCase(accounts) };
}

describe('UpdateMeUseCase', () => {
  it('renames the caller to the trimmed name, under the account lock', async () => {
    const { accounts, account, useCase } = setup();
    await useCase.execute({ accountId: account.id }, { fullName: '  Ahmad Khalil ' });
    expect((await accounts.findById(account.id))?.fullName).toBe('Ahmad Khalil');
    expect(accounts.lockedIds).toEqual([account.id]);
  });

  it.each([
    ['empty', ''],
    ['121 characters', 'a'.repeat(121)],
  ])('rejects a %s name with INVALID_NAME and keeps the old name', async (_label, fullName) => {
    const { accounts, account, useCase } = setup();
    await expect(useCase.execute({ accountId: account.id }, { fullName })).rejects.toMatchObject({
      code: 'INVALID_NAME',
      kind: 'validation',
    });
    expect((await accounts.findById(account.id))?.fullName).toBe('Ahmad');
  });

  it('rejects an actor whose account does not exist with UNAUTHENTICATED', async () => {
    const { useCase } = setup();
    await expect(
      useCase.execute({ accountId: 'gone' }, { fullName: 'Ahmad' }),
    ).rejects.toMatchObject({ code: 'UNAUTHENTICATED' });
  });
});
