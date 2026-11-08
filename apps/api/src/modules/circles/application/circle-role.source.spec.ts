import { circlesTestBed } from '../../../../test/support/circles-test-bed';
import { CircleRoleSource } from './circle-role.source';

describe('CircleRoleSource', () => {
  it('lists a TEACHER role per active circle in an active mosque only', async () => {
    const { circles, clock, seedCircle, deactivateMosque, mosque } = circlesTestBed();
    const a = await seedCircle('A', '+963944000010');
    const b = await seedCircle('B', '+963944000010');
    await seedCircle('Other', '+963944000011');
    b.archive(clock);
    await circles.save(b);

    const source = new CircleRoleSource(circles);
    await expect(source.listRoles(a.teacherAccountId)).resolves.toEqual([
      {
        role: 'TEACHER',
        circleId: a.id,
        circleName: 'A',
        mosqueId: mosque.id,
        mosqueName: 'Al-Noor',
        scheduleDays: [0, 2],
      },
    ]);
    await deactivateMosque();
    await expect(source.listRoles(a.teacherAccountId)).resolves.toEqual([]);
    await expect(source.listRoles('nobody')).resolves.toEqual([]);
  });
});
