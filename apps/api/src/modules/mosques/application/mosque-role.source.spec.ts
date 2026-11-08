import { mosquesTestBed } from '../../../../test/support/mosques-test-bed';
import { MosqueRoleSource } from './mosque-role.source';

describe('MosqueRoleSource', () => {
  it('lists a MANAGER role per active managed mosque only, with its counts', async () => {
    const { mosques, seedMosque, clock } = mosquesTestBed();
    const a = await seedMosque('A', '+963944000001');
    const b = await seedMosque('B', '+963944000002');
    await seedMosque('Other', '+963944000003');
    // Same manager for B, then B is deactivated.
    b.assignManager(a.managerAccountId);
    b.deactivate(clock);
    await mosques.save(b);

    mosques.activeCountsOf = async (mosqueId) =>
      mosqueId === a.id
        ? { activeCircleCount: 4, activeStudentCount: 52 }
        : { activeCircleCount: 0, activeStudentCount: 0 };

    const source = new MosqueRoleSource(mosques);
    await expect(source.listRoles(a.managerAccountId)).resolves.toEqual([
      {
        role: 'MANAGER',
        mosqueId: a.id,
        mosqueName: 'A',
        activeCircleCount: 4,
        activeStudentCount: 52,
      },
    ]);
    b.reactivate();
    await mosques.save(b);
    await expect(source.listRoles(a.managerAccountId)).resolves.toEqual([
      {
        role: 'MANAGER',
        mosqueId: a.id,
        mosqueName: 'A',
        activeCircleCount: 4,
        activeStudentCount: 52,
      },
      {
        role: 'MANAGER',
        mosqueId: b.id,
        mosqueName: 'B',
        activeCircleCount: 0,
        activeStudentCount: 0,
      },
    ]);
    await expect(source.listRoles('nobody')).resolves.toEqual([]);
  });
});
