jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { ADMIN, NON_ADMIN, mosquesTestBed } from '../../../../test/support/mosques-test-bed';
import { RenameMosqueUseCase } from './rename-mosque.use-case';

const UNKNOWN = '019a4f00-0000-7000-8000-000000000000';

describe('RenameMosqueUseCase', () => {
  it('renames and persists the trimmed name', async () => {
    const { access, mosques, profiles, seedMosque } = mosquesTestBed();
    const mosque = await seedMosque('Old', '+963944000001');
    const renamed = await new RenameMosqueUseCase(access, mosques, profiles).execute(
      ADMIN,
      mosque.id,
      ' New ',
    );
    expect(renamed.mosque.name).toBe('New');
    expect(renamed.manager).toEqual({
      accountId: mosque.managerAccountId,
      phone: '+963944000001',
      fullName: null,
      hasPassword: false,
    });
    expect((await mosques.findById(mosque.id))?.name).toBe('New');
    expect(mosques.lockedIds).toEqual([mosque.id]);
  });

  it('rejects an invalid name without saving', async () => {
    const { access, mosques, profiles, seedMosque } = mosquesTestBed();
    const mosque = await seedMosque('Old');
    await expect(
      new RenameMosqueUseCase(access, mosques, profiles).execute(ADMIN, mosque.id, '  '),
    ).rejects.toMatchObject({ code: 'INVALID_MOSQUE_NAME' });
    expect((await mosques.findById(mosque.id))?.name).toBe('Old');
  });

  it('answers MOSQUE_NOT_FOUND for an unknown id and NOT_ALLOWED for a non-admin', async () => {
    const { access, mosques, profiles, seedMosque } = mosquesTestBed();
    const mosque = await seedMosque();
    const useCase = new RenameMosqueUseCase(access, mosques, profiles);
    await expect(useCase.execute(ADMIN, UNKNOWN, 'X')).rejects.toMatchObject({
      code: 'MOSQUE_NOT_FOUND',
      kind: 'not_found',
    });
    await expect(useCase.execute(NON_ADMIN, mosque.id, 'X')).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
    });
  });
});
