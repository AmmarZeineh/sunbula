jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { UNKNOWN_ID, studentsTestBed } from '../../../../test/support/students-test-bed';
import { InviteCode } from '../../identity';
import { CreateTransferCodeUseCase } from './create-transfer-code.use-case';

const PEPPER = 'transfer-pepper';
const GUARDIAN_PHONE = '+963944000100';

async function setup() {
  const bed = await studentsTestBed();
  const { transferCodes } = bed;
  const student = await bed.seedStudent([GUARDIAN_PHONE]);
  return {
    ...bed,
    student,
    guardian: { accountId: await bed.accountIdOf(GUARDIAN_PHONE) },
    createCode: new CreateTransferCodeUseCase(
      bed.access,
      bed.students,
      transferCodes,
      { codePepper: PEPPER },
      bed.clock,
    ),
  };
}

describe('CreateTransferCodeUseCase', () => {
  it('gives an active guardian a 7-day code, storing only its hash', async () => {
    const { createCode, transferCodes, student, guardian, students } = await setup();
    const result = await createCode.execute(guardian, student.id);

    expect(result.code).toMatch(/^[23456789ABCDEFGHJKMNPQRSTUVWXYZ]{8}$/);
    expect(result.expiresAt).toEqual(new Date('2026-11-14T10:00:00Z'));
    expect(transferCodes.ofStudent(student.id)).toEqual([
      expect.objectContaining({
        codeHash: InviteCode.hash(result.code, PEPPER),
        createdBy: guardian.accountId,
        usedAt: null,
        revokedAt: null,
      }),
    ]);
    expect(JSON.stringify([...transferCodes.rows.values()])).not.toContain(result.code);
    expect(students.lockedIds).toContain(student.id);
  });

  it('gives one to the manager of the current mosque', async () => {
    const { createCode, student, manager } = await setup();
    await expect(createCode.execute(manager, student.id)).resolves.toHaveProperty('code');
  });

  it('revokes the older open codes; used codes stay used', async () => {
    const { createCode, transferCodes, student, guardian, manager, clock } = await setup();
    await createCode.execute(guardian, student.id);
    clock.set(new Date('2026-11-08T09:00:00Z'));
    await createCode.execute(manager, student.id);
    const [older, newer] = transferCodes.ofStudent(student.id);
    expect(older).toMatchObject({
      revokedAt: new Date('2026-11-08T09:00:00Z'),
      revokedBy: manager.accountId,
    });
    expect(newer).toMatchObject({ revokedAt: null, revokedBy: null });
  });

  it('is revoked when the manager deactivates the student, recording who', async () => {
    const { createCode, transferCodes, student, guardian, manager, deactivate, clock } =
      await setup();
    await createCode.execute(guardian, student.id);
    clock.set(new Date('2026-11-08T09:00:00Z'));
    await deactivate.execute(manager, student.id);
    expect(transferCodes.ofStudent(student.id)).toEqual([
      expect.objectContaining({
        revokedAt: new Date('2026-11-08T09:00:00Z'),
        revokedBy: manager.accountId,
      }),
    ]);
  });

  it("keeps the manager's code for a deactivated student when deactivate is repeated", async () => {
    const { createCode, transferCodes, student, manager, deactivate } = await setup();
    await deactivate.execute(manager, student.id);
    await createCode.execute(manager, student.id);
    await deactivate.execute(manager, student.id);
    expect(transferCodes.ofStudent(student.id)).toEqual([
      expect.objectContaining({ revokedAt: null }),
    ]);
  });

  it.each([
    ['the teacher of the current circle', 'teacherA'],
    ['the manager of another mosque', 'otherManager'],
  ] as const)('refuses %s with NOT_ALLOWED', async (_who, key) => {
    const bed = await setup();
    await expect(bed.createCode.execute(bed[key], bed.student.id)).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
    });
    expect(bed.transferCodes.rows.size).toBe(0);
  });

  it('refuses the guardian of another child', async () => {
    const { createCode, student, seedStudent, accountIdOf } = await setup();
    await seedStudent(['+963944000101']);
    const otherParent = { accountId: await accountIdOf('+963944000101') };
    await expect(createCode.execute(otherParent, student.id)).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
    });
  });

  it('answers STUDENT_NOT_FOUND for an unknown id', async () => {
    const { createCode, guardian } = await setup();
    await expect(createCode.execute(guardian, UNKNOWN_ID)).rejects.toMatchObject({
      code: 'STUDENT_NOT_FOUND',
    });
  });

  it('lets only the last manager release a deactivated student; a guardian gets 409', async () => {
    const { createCode, student, guardian, manager, deactivate } = await setup();
    await deactivate.execute(manager, student.id);
    await expect(createCode.execute(guardian, student.id)).rejects.toMatchObject({
      code: 'STUDENT_INACTIVE',
      kind: 'conflict',
    });
    await expect(createCode.execute(manager, student.id)).resolves.toHaveProperty('code');
  });

  it('lets a manager who is also a guardian release a deactivated student', async () => {
    const { createCode, transferCodes, seedStudent, manager, deactivate, accounts } = await setup();
    const managerPhone = (await accounts.findById(manager.accountId))?.phone;
    if (!managerPhone) throw new Error('manager has no account');
    const child = await seedStudent([managerPhone]);
    await deactivate.execute(manager, child.id);
    await expect(createCode.execute(manager, child.id)).resolves.toHaveProperty('code');
    expect(transferCodes.ofStudent(child.id)).toHaveLength(1);
  });

  it('refuses the manager to release a deactivated student while the mosque is deactivated', async () => {
    const { createCode, student, manager, deactivate, deactivateMosque } = await setup();
    await deactivate.execute(manager, student.id);
    await deactivateMosque();
    await expect(createCode.execute(manager, student.id)).rejects.toMatchObject({
      code: 'MOSQUE_DEACTIVATED',
    });
  });

  it('refuses the teacher and another manager for a deactivated student', async () => {
    const { createCode, student, manager, teacherA, otherManager, deactivate } = await setup();
    await deactivate.execute(manager, student.id);
    for (const actor of [teacherA, otherManager]) {
      await expect(createCode.execute(actor, student.id)).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
    }
  });

  it('refuses the manager while the mosque is deactivated; the family can still release', async () => {
    const { createCode, student, guardian, manager, deactivateMosque } = await setup();
    await deactivateMosque();
    await expect(createCode.execute(manager, student.id)).rejects.toMatchObject({
      code: 'MOSQUE_DEACTIVATED',
    });
    await expect(createCode.execute(guardian, student.id)).resolves.toHaveProperty('code');
  });
});
