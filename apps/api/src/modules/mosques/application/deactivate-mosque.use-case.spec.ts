jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { ADMIN, NON_ADMIN, mosquesTestBed } from '../../../../test/support/mosques-test-bed';
import { DeactivateMosqueUseCase } from './deactivate-mosque.use-case';
import { ReactivateMosqueUseCase } from './reactivate-mosque.use-case';

const UNKNOWN = '019a4f00-0000-7000-8000-000000000000';

describe('DeactivateMosqueUseCase / ReactivateMosqueUseCase', () => {
  it('deactivates (blocking scoped writes) and reactivates (unblocking them)', async () => {
    const { access, mosques, profiles, seedMosque, clock } = mosquesTestBed();
    const mosque = await seedMosque();
    const deactivate = new DeactivateMosqueUseCase(access, mosques, profiles, clock);
    const reactivate = new ReactivateMosqueUseCase(access, mosques, profiles);

    const off = await deactivate.execute(ADMIN, mosque.id);
    expect(off.mosque).toMatchObject({ status: 'DEACTIVATED', deactivatedAt: clock.now() });
    expect(off.manager.accountId).toBe(mosque.managerAccountId);
    await expect(access.assertMosqueWritable(mosque.id)).rejects.toMatchObject({
      code: 'MOSQUE_DEACTIVATED',
      kind: 'conflict',
    });

    const on = await reactivate.execute(ADMIN, mosque.id);
    expect(on.mosque).toMatchObject({ status: 'ACTIVE', deactivatedAt: null });
    expect(on.manager.accountId).toBe(mosque.managerAccountId);
    await expect(access.assertMosqueWritable(mosque.id)).resolves.toBeUndefined();
    // Both lock the mosque row, so a concurrent rename cannot write the old status back.
    expect(mosques.lockedIds).toEqual([mosque.id, mosque.id]);
  });

  it('answers MOSQUE_NOT_FOUND for an unknown id and NOT_ALLOWED for a non-admin', async () => {
    const { access, mosques, profiles, seedMosque, clock } = mosquesTestBed();
    const mosque = await seedMosque();
    for (const useCase of [
      new DeactivateMosqueUseCase(access, mosques, profiles, clock),
      new ReactivateMosqueUseCase(access, mosques, profiles),
    ]) {
      await expect(useCase.execute(ADMIN, UNKNOWN)).rejects.toMatchObject({
        code: 'MOSQUE_NOT_FOUND',
      });
      await expect(useCase.execute(NON_ADMIN, mosque.id)).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
    }
    expect((await mosques.findById(mosque.id))?.status).toBe('ACTIVE');
  });
});
