jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { ADMIN, NON_ADMIN, mosquesTestBed } from '../../../../test/support/mosques-test-bed';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { ReplaceManagerUseCase } from './replace-manager.use-case';

const UNKNOWN = '019a4f00-0000-7000-8000-000000000000';
const by = (managerPhone: string, managerName = 'Ahmad Khalil') => ({ managerPhone, managerName });

function setup() {
  const bed = mosquesTestBed();
  const useCase = new ReplaceManagerUseCase(bed.access, bed.mosques, bed.resolver, bed.profiles);
  return { ...bed, useCase };
}

describe('ReplaceManagerUseCase', () => {
  it('moves the mosque to an active account without an invite; the old account stays', async () => {
    const { useCase, accounts, mosques, seedMosque } = setup();
    const mosque = await seedMosque('Al-Noor', '+963944000001');
    const next = accounts.add(PhoneNumber.parse('+963944000002'), 'hashed:pw');

    const result = await useCase.execute(ADMIN, mosque.id, by('0944 000 002'));
    expect(result).toEqual({
      mosque: expect.objectContaining({ managerAccountId: next.id }),
      manager: {
        accountId: next.id,
        phone: '+963944000002',
        fullName: 'Ahmad Khalil',
        hasPassword: true,
      },
    });
    expect((await mosques.findById(mosque.id))?.managerAccountId).toBe(next.id);
    // Mosque before account: the mosque row is locked first (see the lock order).
    expect(mosques.lockedIds).toEqual([mosque.id]);
    expect(await accounts.findById(mosque.managerAccountId)).not.toBeNull();
  });

  it('returns an invite when the new manager has no password, naming the new account', async () => {
    const { useCase, accounts, seedMosque } = setup();
    const mosque = await seedMosque();
    const result = await useCase.execute(ADMIN, mosque.id, by('+963944000009'));
    expect(result.invite?.whatsappUrl).toMatch(/^https:\/\/wa\.me\/963944000009\?/);
    expect((await accounts.findById(result.mosque.managerAccountId))?.fullName).toBe(
      'Ahmad Khalil',
    );
  });

  it('answers MOSQUE_NOT_FOUND without creating the account', async () => {
    const { useCase, accounts } = setup();
    await expect(useCase.execute(ADMIN, UNKNOWN, by('+963944000009'))).rejects.toMatchObject({
      code: 'MOSQUE_NOT_FOUND',
    });
    expect(accounts.byId.size).toBe(0);
  });

  it('rejects INVALID_PHONE and non-admins without changes', async () => {
    const { useCase, mosques, seedMosque } = setup();
    const mosque = await seedMosque();
    await expect(useCase.execute(ADMIN, mosque.id, by('nope'))).rejects.toMatchObject({
      code: 'INVALID_PHONE',
    });
    await expect(useCase.execute(NON_ADMIN, mosque.id, by('+963944000009'))).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
    });
    expect((await mosques.findById(mosque.id))?.managerAccountId).toBe(mosque.managerAccountId);
  });
});
