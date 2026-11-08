import { InMemoryAccounts } from '../../../../test/support/identity-fakes';
import { FakeAccessRead } from '../../../../test/support/mosque-fakes';
import { AccessPolicy } from '../../../shared/application/access-policy';
import { RoleSourceRegistry } from '../../../shared/application/role-source.registry';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { FindAccountByPhoneUseCase } from './find-account-by-phone.use-case';

function setup() {
  const accounts = new InMemoryAccounts();
  const admin = accounts.add(PhoneNumber.parse('+963944000001'), 'hashed:pw');
  const roles = new RoleSourceRegistry();
  roles.register({
    listRoles: async (accountId) =>
      accountId === admin.id
        ? []
        : [{ role: 'GUARDIAN', studentId: 's1', studentName: 'Omar', mosqueName: 'Al-Noor' }],
  });
  const useCase = new FindAccountByPhoneUseCase(
    new AccessPolicy(new FakeAccessRead([admin.id])),
    accounts,
    roles,
  );
  return { accounts, admin, useCase };
}

describe('FindAccountByPhoneUseCase', () => {
  it('finds the account behind any format of the number, with its password state and roles', async () => {
    const { accounts, admin, useCase } = setup();
    const target = accounts.add(PhoneNumber.parse('+963944123456'));
    target.rename('Khalid');

    await expect(useCase.execute({ accountId: admin.id }, '0944 123 456')).resolves.toEqual({
      accountId: target.id,
      phone: '+963944123456',
      fullName: 'Khalid',
      hasPassword: false,
      roles: [{ role: 'GUARDIAN', studentId: 's1', studentName: 'Omar', mosqueName: 'Al-Noor' }],
    });
  });

  it('tells that an account has a password', async () => {
    const { accounts, admin, useCase } = setup();
    accounts.add(PhoneNumber.parse('+963944123457'), 'hashed:pw');

    await expect(useCase.execute({ accountId: admin.id }, '+963944123457')).resolves.toMatchObject({
      hasPassword: true,
      fullName: null,
    });
  });

  it('answers ACCOUNT_NOT_FOUND when nobody has the number', async () => {
    const { admin, useCase } = setup();
    await expect(useCase.execute({ accountId: admin.id }, '0944 999 999')).rejects.toMatchObject({
      code: 'ACCOUNT_NOT_FOUND',
      kind: 'not_found',
    });
  });

  it('refuses a caller who is not a platform admin before looking anything up', async () => {
    const { accounts, useCase } = setup();
    const caller = accounts.add(PhoneNumber.parse('+963944000002'), 'hashed:pw');
    await expect(useCase.execute({ accountId: caller.id }, 'not a phone')).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
      kind: 'forbidden',
    });
  });

  it('answers INVALID_PHONE for a number that cannot be parsed', async () => {
    const { admin, useCase } = setup();
    await expect(useCase.execute({ accountId: admin.id }, 'not a phone')).rejects.toMatchObject({
      code: 'INVALID_PHONE',
    });
  });
});
