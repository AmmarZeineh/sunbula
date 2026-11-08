import { ADMIN, NON_ADMIN, mosquesTestBed } from '../../../../test/support/mosques-test-bed';
import { ListMosquesUseCase } from './list-mosques.use-case';

describe('ListMosquesUseCase', () => {
  it('lists active and deactivated mosques for an admin', async () => {
    const { access, mosques, profiles, seedMosque, clock } = mosquesTestBed();
    const a = await seedMosque('A', '+963944000001');
    const b = await seedMosque('B', '+963944000002');
    b.deactivate(clock);
    await mosques.save(b);

    const list = await new ListMosquesUseCase(access, mosques, profiles).execute(ADMIN);
    expect(list.map(({ mosque, manager }) => [mosque.id, mosque.status, manager.phone])).toEqual([
      [a.id, 'ACTIVE', '+963944000001'],
      [b.id, 'DEACTIVATED', '+963944000002'],
    ]);
  });

  it('rejects a non-admin with NOT_ALLOWED', async () => {
    const { access, mosques, profiles } = mosquesTestBed();
    const useCase = new ListMosquesUseCase(access, mosques, profiles);
    await expect(useCase.execute(NON_ADMIN)).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
    });
  });
});
