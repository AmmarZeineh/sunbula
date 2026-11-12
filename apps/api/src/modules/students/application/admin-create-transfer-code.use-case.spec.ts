jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { UNKNOWN_ID, studentsTestBed } from '../../../../test/support/students-test-bed';
import { InviteCode } from '../../identity';
import { AdminCreateTransferCodeUseCase } from './admin-create-transfer-code.use-case';
import { TransferCodeIssuer } from './transfer-code-issuer';

const PEPPER = 'transfer-pepper';
const GUARDIAN_PHONE = '+963944000100';

async function setup() {
  const bed = await studentsTestBed();
  const student = await bed.seedStudent([GUARDIAN_PHONE]);
  return {
    ...bed,
    student,
    guardian: { accountId: await bed.accountIdOf(GUARDIAN_PHONE) },
    createCode: new AdminCreateTransferCodeUseCase(
      bed.access,
      bed.students,
      new TransferCodeIssuer(bed.transferCodes, { codePepper: PEPPER }, bed.clock),
    ),
  };
}

describe('AdminCreateTransferCodeUseCase', () => {
  it("admin creates code only for a deactivated mosque's student", async () => {
    const { createCode, transferCodes, student, admin, students, deactivateMosque } = await setup();
    await deactivateMosque();
    const result = await createCode.execute(admin, student.id);

    expect(result.expiresAt).toEqual(new Date('2026-11-14T10:00:00Z'));
    expect(transferCodes.ofStudent(student.id)).toEqual([
      expect.objectContaining({
        codeHash: InviteCode.hash(result.code, PEPPER),
        createdBy: admin.accountId,
        usedAt: null,
        revokedAt: null,
      }),
    ]);
    expect(students.lockedIds).toContain(student.id);
  });

  it('admin on active mosque gets 409 MOSQUE_ACTIVE', async () => {
    const { createCode, transferCodes, student, admin } = await setup();
    await expect(createCode.execute(admin, student.id)).rejects.toMatchObject({
      code: 'MOSQUE_ACTIVE',
      kind: 'conflict',
    });
    expect(transferCodes.rows.size).toBe(0);
  });

  it('releases an inactive student of a deactivated mosque', async () => {
    const { createCode, student, admin, manager, deactivate, deactivateMosque } = await setup();
    await deactivate.execute(manager, student.id);
    await deactivateMosque();
    await expect(createCode.execute(admin, student.id)).resolves.toHaveProperty('code');
  });

  it('revokes the older open code', async () => {
    const { createCode, transferCodes, student, admin, clock, deactivateMosque } = await setup();
    await deactivateMosque();
    await createCode.execute(admin, student.id);
    clock.set(new Date('2026-11-08T09:00:00Z'));
    await createCode.execute(admin, student.id);
    const [older, newer] = transferCodes.ofStudent(student.id);
    expect(older).toMatchObject({
      revokedAt: new Date('2026-11-08T09:00:00Z'),
      revokedBy: admin.accountId,
    });
    expect(newer).toMatchObject({ revokedAt: null });
  });

  it.each([
    ['the mosque manager', 'manager'],
    ['a guardian', 'guardian'],
    ['the teacher', 'teacherA'],
  ] as const)('refuses %s with NOT_ALLOWED', async (_who, key) => {
    const bed = await setup();
    await bed.deactivateMosque();
    await expect(bed.createCode.execute(bed[key], bed.student.id)).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
    });
    await expect(bed.createCode.execute(bed[key], UNKNOWN_ID)).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
    });
    expect(bed.transferCodes.rows.size).toBe(0);
  });

  it('answers STUDENT_NOT_FOUND to the admin for an unknown id', async () => {
    const { createCode, admin } = await setup();
    await expect(createCode.execute(admin, UNKNOWN_ID)).rejects.toMatchObject({
      code: 'STUDENT_NOT_FOUND',
    });
  });
});
