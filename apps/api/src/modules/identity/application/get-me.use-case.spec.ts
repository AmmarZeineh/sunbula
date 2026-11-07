import { InMemoryAccounts } from '../../../../test/support/identity-fakes';
import { RoleSourceRegistry } from '../../../shared/application/role-source.registry';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { GetMeUseCase } from './get-me.use-case';

describe('GetMeUseCase', () => {
  it('returns the account phone, name and the roles of every source', async () => {
    const accounts = new InMemoryAccounts();
    const account = accounts.add(PhoneNumber.parse('+963944000001'));
    account.rename('Ahmad');
    const roles = new RoleSourceRegistry();
    roles.register({ listRoles: async () => [{ role: 'ADMIN' }] });

    await expect(
      new GetMeUseCase(accounts, roles).execute({ accountId: account.id }),
    ).resolves.toEqual({
      accountId: account.id,
      phone: '+963944000001',
      fullName: 'Ahmad',
      roles: [{ role: 'ADMIN' }],
    });
  });

  it('rejects an actor whose account does not exist with UNAUTHENTICATED', async () => {
    const useCase = new GetMeUseCase(new InMemoryAccounts(), new RoleSourceRegistry());
    await expect(useCase.execute({ accountId: 'gone' })).rejects.toMatchObject({
      code: 'UNAUTHENTICATED',
      kind: 'unauthorized',
    });
  });
});
