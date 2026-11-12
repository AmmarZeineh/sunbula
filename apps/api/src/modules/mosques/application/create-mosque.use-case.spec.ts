jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { ADMIN, NON_ADMIN, mosquesTestBed } from '../../../../test/support/mosques-test-bed';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { CreateMosqueUseCase } from './create-mosque.use-case';

function setup() {
  const bed = mosquesTestBed();
  const useCase = new CreateMosqueUseCase(
    bed.access,
    bed.mosques,
    bed.resolver,
    bed.profiles,
    bed.clock,
  );
  return { ...bed, useCase };
}

describe('CreateMosqueUseCase', () => {
  it('creates the manager account and returns an invite for a new number', async () => {
    const { useCase, accounts, mosques, invites } = setup();
    const result = await useCase.execute(ADMIN, {
      name: ' Al-Noor ',
      managerPhone: '0944 123 456',
      managerName: ' Ahmad Khalil ',
    });

    const manager = await accounts.findByPhone(PhoneNumber.parse('+963944123456'));
    expect(manager?.passwordHash).toBeNull();
    expect(manager?.fullName).toBe('Ahmad Khalil');
    expect(result.mosque).toMatchObject({
      name: 'Al-Noor',
      status: 'ACTIVE',
      managerAccountId: manager?.id,
    });
    expect(result.manager).toEqual({
      accountId: manager?.id,
      phone: '+963944123456',
      fullName: 'Ahmad Khalil',
      hasPassword: false,
    });
    expect(result.invite?.whatsappUrl).toMatch(/^https:\/\/wa\.me\/963944123456\?/);
    expect((await invites.findActiveByAccount(manager?.id ?? ''))?.issuedBy).toBe(ADMIN.accountId);
    expect(await mosques.findById(result.mosque.id)).not.toBeNull();
  });

  it('reuses an account that has a password and returns no invite', async () => {
    const { useCase, accounts, invites } = setup();
    const existing = accounts.add(PhoneNumber.parse('+963944123456'), 'hashed:pw');
    existing.rename('Ahmad Khalil');
    const result = await useCase.execute(ADMIN, {
      name: 'Al-Noor',
      managerPhone: '944123456',
      managerName: 'Someone Else',
    });

    expect(result.mosque.managerAccountId).toBe(existing.id);
    expect(existing.fullName).toBe('Ahmad Khalil');
    expect(result).not.toHaveProperty('invite');
    expect(accounts.byId.size).toBe(1);
    expect(invites.byId.size).toBe(0);
  });

  it('rejects a non-admin with NOT_ALLOWED before touching any account', async () => {
    const { useCase, accounts, mosques } = setup();
    await expect(
      useCase.execute(NON_ADMIN, {
        name: 'Al-Noor',
        managerPhone: '+963944123456',
        managerName: 'Ahmad',
      }),
    ).rejects.toMatchObject({ code: 'NOT_ALLOWED' });
    expect(accounts.byId.size).toBe(0);
    expect(mosques.byId.size).toBe(0);
  });

  it('rejects an unparseable phone with INVALID_PHONE', async () => {
    const { useCase, accounts } = setup();
    await expect(
      useCase.execute(ADMIN, { name: 'Al-Noor', managerPhone: '12345', managerName: 'Ahmad' }),
    ).rejects.toMatchObject({ code: 'INVALID_PHONE', kind: 'validation' });
    expect(accounts.byId.size).toBe(0);
  });
});
