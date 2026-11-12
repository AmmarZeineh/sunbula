jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { UNKNOWN_ID, studentsTestBed } from '../../../../test/support/students-test-bed';
import { AdminListMosqueStudentsUseCase } from './admin-list-mosque-students.use-case';

async function setup() {
  const bed = await studentsTestBed();
  const add = async (fullName: string, circleId = bed.circleA.id) =>
    (
      await bed.create.execute(bed.manager, circleId, {
        fullName,
        gender: 'MALE',
        guardians: [{ phone: '+963944000100', name: 'Guardian' }],
      })
    ).student;
  return { ...bed, add, list: new AdminListMosqueStudentsUseCase(bed.access, bed.students) };
}

describe('AdminListMosqueStudentsUseCase', () => {
  it("lists the mosque's current students, inactive ones included, sorted by fullName", async () => {
    const { list, add, admin, manager, mosque, deactivate, circleB, deactivateMosque } =
      await setup();
    const zaid = await add('زيد');
    const ahmad = await add('أحمد', circleB.id);
    const bilal = await add('بلال');
    await deactivate.execute(manager, bilal.id);
    await deactivateMosque();

    const listed = await list.execute(admin, mosque.id);
    expect(listed.map((s) => [s.fullName, s.status])).toEqual([
      ['أحمد', 'ACTIVE'],
      ['بلال', 'INACTIVE'],
      ['زيد', 'ACTIVE'],
    ]);
    expect(listed.map((s) => s.id)).toEqual([ahmad.id, bilal.id, zaid.id]);
  });

  it("leaves out another mosque's students", async () => {
    const { list, add, admin, otherMosque, otherCircle, otherManager, create } = await setup();
    await add('Omar');
    await create.execute(otherManager, otherCircle.id, {
      fullName: 'Ali',
      gender: 'MALE',
      guardians: [{ phone: '+963944000101', name: 'Guardian' }],
    });
    expect((await list.execute(admin, otherMosque.id)).map((s) => s.fullName)).toEqual(['Ali']);
  });

  it('refuses a non-admin with NOT_ALLOWED, even the mosque manager', async () => {
    const { list, manager, mosque } = await setup();
    await expect(list.execute(manager, mosque.id)).rejects.toMatchObject({ code: 'NOT_ALLOWED' });
  });

  it('answers MOSQUE_NOT_FOUND for an unknown mosque', async () => {
    const { list, admin } = await setup();
    await expect(list.execute(admin, UNKNOWN_ID)).rejects.toMatchObject({
      code: 'MOSQUE_NOT_FOUND',
    });
  });
});
