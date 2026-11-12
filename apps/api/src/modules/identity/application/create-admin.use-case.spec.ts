jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { FakeHasher, InMemoryAccounts } from '../../../../test/support/identity-fakes';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { CreateAdminUseCase } from './create-admin.use-case';

describe('CreateAdminUseCase', () => {
  it('create-admin makes the owner admin', async () => {
    const accounts = new InMemoryAccounts();
    const id = await new CreateAdminUseCase(accounts, new FakeHasher()).execute({
      phone: '0944 000 001',
      password: 'admin-password',
      fullName: 'Owner',
    });
    const account = await accounts.findById(id);
    expect(account?.isOwnerAdmin).toBe(true);
    expect(account?.isPlatformAdmin).toBe(true);
  });

  it('create-admin on the owner resets its password', async () => {
    const accounts = new InMemoryAccounts();
    const useCase = new CreateAdminUseCase(accounts, new FakeHasher());
    const command = { phone: '0944 000 001', password: 'first-password', fullName: 'Owner' };
    const id = await useCase.execute(command);
    await useCase.execute({ ...command, password: 'second-password' });
    expect((await accounts.findById(id))?.passwordHash).toBe('hashed:second-password');
    expect(accounts.byId.size).toBe(1);
  });

  it('creates a platform admin with the given password', async () => {
    const accounts = new InMemoryAccounts();
    const id = await new CreateAdminUseCase(accounts, new FakeHasher()).execute({
      phone: '0944 000 001',
      password: 'admin-password',
      fullName: ' Platform Admin ',
    });
    const account = await accounts.findById(id);
    expect(account?.phone).toBe('+963944000001');
    expect(account?.fullName).toBe('Platform Admin');
    expect(account?.isPlatformAdmin).toBe(true);
    expect(account?.passwordHash).toBe('hashed:admin-password');
  });

  it('promotes an existing account instead of creating a second one', async () => {
    const accounts = new InMemoryAccounts();
    const existing = accounts.add(PhoneNumber.parse('+963944000001'));
    const id = await new CreateAdminUseCase(accounts, new FakeHasher()).execute({
      phone: '+963944000001',
      password: 'admin-password',
      fullName: 'Platform Admin',
    });
    expect(id).toBe(existing.id);
    expect(accounts.byId.size).toBe(1);
    expect(existing.isPlatformAdmin).toBe(true);
  });

  it('changes the account row locked in the transaction', async () => {
    const accounts = new InMemoryAccounts();
    const existing = accounts.add(PhoneNumber.parse('+963944000001'));
    await new CreateAdminUseCase(accounts, new FakeHasher()).execute({
      phone: '0944 000 001',
      password: 'admin-password',
      fullName: 'Platform Admin',
    });
    expect(accounts.lockedIds).toEqual([existing.id]);
  });

  it('enforces the password policy', async () => {
    const accounts = new InMemoryAccounts();
    await expect(
      new CreateAdminUseCase(accounts, new FakeHasher()).execute({
        phone: '+963944000001',
        password: 'short',
        fullName: 'Platform Admin',
      }),
    ).rejects.toMatchObject({ code: 'PASSWORD_TOO_SHORT' });
    expect(accounts.byId.size).toBe(0);
  });

  it('fills in a missing name but never overwrites an existing one', async () => {
    const accounts = new InMemoryAccounts();
    const unnamed = accounts.add(PhoneNumber.parse('+963944000001'));
    const named = accounts.add(PhoneNumber.parse('+963944000002'));
    named.rename('Ahmad');
    const useCase = new CreateAdminUseCase(accounts, new FakeHasher());
    for (const phone of ['+963944000001', '+963944000002']) {
      await useCase.execute({ phone, password: 'admin-password', fullName: 'Platform Admin' });
    }
    expect(unnamed.fullName).toBe('Platform Admin');
    expect(named.fullName).toBe('Ahmad');
  });

  it('rejects an invalid name with INVALID_NAME and writes nothing', async () => {
    const accounts = new InMemoryAccounts();
    await expect(
      new CreateAdminUseCase(accounts, new FakeHasher()).execute({
        phone: '+963944000001',
        password: 'admin-password',
        fullName: ' ',
      }),
    ).rejects.toMatchObject({ code: 'INVALID_NAME' });
    expect(accounts.byId.size).toBe(0);
  });
});
