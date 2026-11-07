import { mosquesTestBed } from '../../../../test/support/mosques-test-bed';
import { MosqueRoleSource } from './mosque-role.source';

describe('MosqueRoleSource', () => {
  it('lists a MANAGER role per active managed mosque only', async () => {
    const { mosques, seedMosque, clock } = mosquesTestBed();
    const a = await seedMosque('A', '+963944000001');
    const b = await seedMosque('B', '+963944000002');
    await seedMosque('Other', '+963944000003');
    // Same manager for B, then B is deactivated.
    b.assignManager(a.managerAccountId);
    b.deactivate(clock);
    await mosques.save(b);

    const source = new MosqueRoleSource(mosques);
    await expect(source.listRoles(a.managerAccountId)).resolves.toEqual([
      { role: 'MANAGER', mosqueId: a.id, mosqueName: 'A' },
    ]);
    b.reactivate();
    await mosques.save(b);
    await expect(source.listRoles(a.managerAccountId)).resolves.toEqual([
      { role: 'MANAGER', mosqueId: a.id, mosqueName: 'A' },
      { role: 'MANAGER', mosqueId: b.id, mosqueName: 'B' },
    ]);
    await expect(source.listRoles('nobody')).resolves.toEqual([]);
  });
});
