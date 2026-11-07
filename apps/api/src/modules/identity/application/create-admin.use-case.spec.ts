jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { FakeHasher, InMemoryAccounts } from '../../../../test/support/identity-fakes';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { CreateAdminUseCase } from './create-admin.use-case';

describe('CreateAdminUseCase', () => {
  it('creates a platform admin with the given password', async () => {
    const accounts = new InMemoryAccounts();
    const id = await new CreateAdminUseCase(accounts, new FakeHasher()).execute({
      phone: '0944 000 001',
      password: 'admin-password',
    });
    const account = await accounts.findById(id);
    expect(account?.phone).toBe('+963944000001');
    expect(account?.isPlatformAdmin).toBe(true);
    expect(account?.passwordHash).toBe('hashed:admin-password');
  });

  it('promotes an existing account instead of creating a second one', async () => {
    const accounts = new InMemoryAccounts();
    const existing = accounts.add(PhoneNumber.parse('+963944000001'));
    const id = await new CreateAdminUseCase(accounts, new FakeHasher()).execute({
      phone: '+963944000001',
      password: 'admin-password',
    });
    expect(id).toBe(existing.id);
    expect(accounts.byId.size).toBe(1);
    expect(existing.isPlatformAdmin).toBe(true);
  });

  it('enforces the password policy', async () => {
    const accounts = new InMemoryAccounts();
    await expect(
      new CreateAdminUseCase(accounts, new FakeHasher()).execute({
        phone: '+963944000001',
        password: 'short',
      }),
    ).rejects.toMatchObject({ code: 'PASSWORD_TOO_SHORT' });
    expect(accounts.byId.size).toBe(0);
  });
});
