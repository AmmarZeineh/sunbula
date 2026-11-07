import { ADMIN, NON_ADMIN, mosquesTestBed } from '../../../../test/support/mosques-test-bed';
import { ListMosquesUseCase } from './list-mosques.use-case';

describe('ListMosquesUseCase', () => {
  it('lists active and deactivated mosques for an admin', async () => {
    const { access, mosques, seedMosque, clock } = mosquesTestBed();
    const a = await seedMosque('A', '+963944000001');
    const b = await seedMosque('B', '+963944000002');
    b.deactivate(clock);
    await mosques.save(b);

    const list = await new ListMosquesUseCase(access, mosques).execute(ADMIN);
    expect(list.map((m) => [m.id, m.status])).toEqual([
      [a.id, 'ACTIVE'],
      [b.id, 'DEACTIVATED'],
    ]);
  });

  it('rejects a non-admin with NOT_ALLOWED', async () => {
    const { access, mosques } = mosquesTestBed();
    await expect(new ListMosquesUseCase(access, mosques).execute(NON_ADMIN)).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
    });
  });
});
