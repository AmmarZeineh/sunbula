jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { studentsTestBed } from '../../../../test/support/students-test-bed';
import { GuardianRoleSource } from './guardian-role.source';

describe('GuardianRoleSource', () => {
  it('lists a GUARDIAN role per active guardianship with the student and mosque names', async () => {
    const { guardianships, clock, seedStudent, accountIdOf } = await studentsTestBed();
    const omar = await seedStudent(['+963944000100']);
    const sara = await seedStudent(['+963944000100', '+963944000101']);
    const parent = await accountIdOf('+963944000100');
    const source = new GuardianRoleSource(guardianships);

    await expect(source.listRoles(parent)).resolves.toEqual([
      { role: 'GUARDIAN', studentId: omar.id, studentName: 'Omar', mosqueName: 'Al-Noor' },
      { role: 'GUARDIAN', studentId: sara.id, studentName: 'Omar', mosqueName: 'Al-Noor' },
    ]);

    const g = await guardianships.findActive(omar.id, parent);
    g?.remove(clock);
    if (g) await guardianships.save(g);
    await expect(source.listRoles(parent)).resolves.toEqual([
      expect.objectContaining({ studentId: sara.id }),
    ]);
    await expect(source.listRoles('nobody')).resolves.toEqual([]);
  });
});
