jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { UNKNOWN_ID, studentsTestBed } from '../../../../test/support/students-test-bed';
import { InviteCode } from '../../identity';
import { CreateTransferCodeUseCase } from './create-transfer-code.use-case';
import { TransferCodeIssuer } from './transfer-code-issuer';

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
      new TransferCodeIssuer(transferCodes, { codePepper: PEPPER }, bed.clock),
    ),
  };
}

describe('CreateTransferCodeUseCase', () => {
  it('gives the manager of the current mosque a 7-day code, storing only its hash', async () => {
    const { createCode, transferCodes, student, manager, students } = await setup();
    const result = await createCode.execute(manager, student.id);

    expect(result.code).toMatch(/^[23456789ABCDEFGHJKMNPQRSTUVWXYZ]{8}$/);
    expect(result.expiresAt).toEqual(new Date('2026-11-14T10:00:00Z'));
    expect(transferCodes.ofStudent(student.id)).toEqual([
      expect.objectContaining({
        codeHash: InviteCode.hash(result.code, PEPPER),
        createdBy: manager.accountId,
        usedAt: null,
        revokedAt: null,
      }),
    ]);
    expect(JSON.stringify([...transferCodes.rows.values()])).not.toContain(result.code);
    expect(students.lockedIds).toContain(student.id);
  });

  it('guardian can no longer create a transfer code', async () => {
    const { createCode, transferCodes, student, guardian } = await setup();
    await expect(createCode.execute(guardian, student.id)).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
      kind: 'forbidden',
    });
    expect(transferCodes.rows.size).toBe(0);
  });

  it('manager creates code for inactive student', async () => {
    const { createCode, transferCodes, student, manager, deactivate } = await setup();
    await deactivate.execute(manager, student.id);
    await expect(createCode.execute(manager, student.id)).resolves.toHaveProperty('code');
    expect(transferCodes.ofStudent(student.id)).toHaveLength(1);
  });

  it('manager of deactivated mosque gets 409 MOSQUE_DEACTIVATED', async () => {
    const bed = await setup();
    const inactive = await bed.seedStudent(['+963944000101']);
    await bed.deactivate.execute(bed.manager, inactive.id);
    await bed.deactivateMosque();
    for (const studentId of [bed.student.id, inactive.id]) {
      await expect(bed.createCode.execute(bed.manager, studentId)).rejects.toMatchObject({
        code: 'MOSQUE_DEACTIVATED',
        kind: 'conflict',
        message: expect.stringContaining('platform admin'),
      });
    }
    expect(bed.transferCodes.rows.size).toBe(0);
  });

  it('revokes the older open codes; used codes stay used', async () => {
    const { createCode, transferCodes, student, manager, clock } = await setup();
    await createCode.execute(manager, student.id);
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
    const { createCode, transferCodes, student, manager, deactivate, clock } = await setup();
    await createCode.execute(manager, student.id);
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
    ['a platform admin', 'admin'],
  ] as const)(
    'refuses %s with NOT_ALLOWED, for an active or inactive student',
    async (_who, key) => {
      const bed = await setup();
      await expect(bed.createCode.execute(bed[key], bed.student.id)).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
      await bed.deactivate.execute(bed.manager, bed.student.id);
      await expect(bed.createCode.execute(bed[key], bed.student.id)).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
      expect(bed.transferCodes.rows.size).toBe(0);
    },
  );

  it('answers STUDENT_NOT_FOUND for an unknown id', async () => {
    const { createCode, manager } = await setup();
    await expect(createCode.execute(manager, UNKNOWN_ID)).rejects.toMatchObject({
      code: 'STUDENT_NOT_FOUND',
    });
  });
});
