jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { UNKNOWN_ID, studentsTestBed } from '../../../../test/support/students-test-bed';
import { CreateTransferCodeUseCase } from './create-transfer-code.use-case';
import { RedeemTransferUseCase } from './redeem-transfer.use-case';
import { TransferCodeIssuer } from './transfer-code-issuer';

const settings = { codePepper: 'transfer-pepper' };
const GUARDIAN_PHONE = '+963944000100';

async function setup() {
  const bed = await studentsTestBed();
  const { transferCodes, revisions } = bed;
  const student = await bed.seedStudent([GUARDIAN_PHONE]);
  const guardian = { accountId: await bed.accountIdOf(GUARDIAN_PHONE) };
  const createCode = new CreateTransferCodeUseCase(
    bed.access,
    bed.students,
    new TransferCodeIssuer(transferCodes, settings, bed.clock),
  );
  const redeem = new RedeemTransferUseCase(
    bed.access,
    bed.students,
    bed.circles,
    transferCodes,
    revisions,
    settings,
    bed.clock,
  );
  /** Redeems into the other mosque's circle as its manager, unless told otherwise. */
  const transfer = (code: string, circleId = bed.otherCircle.id, actor = bed.otherManager) =>
    redeem.execute(actor, bed.otherMosque.id, { code, circleId });
  return {
    ...bed,
    student,
    guardian,
    transfer,
    redeem,
    createCode,
    newCode: async () => (await createCode.execute(bed.manager, student.id)).code,
  };
}

describe('RedeemTransferUseCase', () => {
  it('moves the student into the target circle and mosque, guardians unchanged', async () => {
    const bed = await setup();
    const code = await bed.newCode();
    bed.clock.set(new Date('2026-11-10T08:00:00Z'));
    const moved = await bed.transfer(code);

    expect(moved.toProps()).toMatchObject({
      currentMosqueId: bed.otherMosque.id,
      currentCircleId: bed.otherCircle.id,
      status: 'ACTIVE',
    });
    const stored = await bed.students.findById(bed.student.id);
    expect(stored?.currentMosqueId).toBe(bed.otherMosque.id);
    expect(bed.students.enrollmentsOf(bed.student.id)).toEqual([
      expect.objectContaining({
        mosqueId: bed.mosque.id,
        circleId: bed.circleA.id,
        endedAt: new Date('2026-11-10T08:00:00Z'),
      }),
      expect.objectContaining({
        mosqueId: bed.otherMosque.id,
        circleId: bed.otherCircle.id,
        startedAt: new Date('2026-11-10T08:00:00Z'),
        endedAt: null,
      }),
    ]);
    expect(bed.transferCodes.ofStudent(bed.student.id)[0]?.usedAt).toEqual(
      new Date('2026-11-10T08:00:00Z'),
    );
    expect(
      await bed.guardianships.findActive(bed.student.id, bed.guardian.accountId),
    ).not.toBeNull();
  });

  it('locks the student and the target circle', async () => {
    const bed = await setup();
    const code = await bed.newCode();
    bed.students.lockedIds.length = 0;
    bed.circles.lockedIds.length = 0;
    bed.lockLog.length = 0;
    await bed.transfer(code);
    expect(bed.students.lockedIds).toEqual([bed.student.id]);
    expect(bed.circles.lockedIds).toEqual([bed.otherCircle.id]);
    // Circle → Student, the order every write follows.
    expect(bed.lockLog).toEqual([`circle:${bed.otherCircle.id}`, `student:${bed.student.id}`]);
  });

  it('accepts the code typed in lower case with spaces or dashes', async () => {
    const bed = await setup();
    const code = await bed.newCode();
    const typed = `${code.slice(0, 4)}-${code.slice(4)} `.toLowerCase();
    await expect(bed.transfer(typed)).resolves.toBeDefined();
  });

  it('is single use: 409 TRANSFER_CODE_USED the second time', async () => {
    const bed = await setup();
    const code = await bed.newCode();
    await bed.transfer(code);
    const third = await bed.addMosque('Third', bed.otherManager.accountId);
    const thirdCircle = await bed.addCircle(third.id, 'T', '+963944000013');
    await expect(
      bed.redeem.execute(bed.otherManager, third.id, { code, circleId: thirdCircle.circle.id }),
    ).rejects.toMatchObject({ code: 'TRANSFER_CODE_USED', kind: 'conflict' });
  });

  it('expires 7 days after creation: valid at the instant, 409 TRANSFER_CODE_EXPIRED after', async () => {
    const bed = await setup();
    const code = await bed.newCode();
    bed.clock.set(new Date('2026-11-14T10:00:00.001Z'));
    await expect(bed.transfer(code)).rejects.toMatchObject({
      code: 'TRANSFER_CODE_EXPIRED',
      kind: 'conflict',
    });
    bed.clock.set(new Date('2026-11-14T10:00:00Z'));
    await expect(bed.transfer(code)).resolves.toBeDefined();
  });

  it('refuses a code replaced by a newer one with 409 TRANSFER_CODE_REVOKED', async () => {
    const bed = await setup();
    const older = await bed.newCode();
    const newer = await bed.newCode();
    await expect(bed.transfer(older)).rejects.toMatchObject({ code: 'TRANSFER_CODE_REVOKED' });
    await expect(bed.transfer(newer)).resolves.toBeDefined();
  });

  it('answers 400 INVALID_TRANSFER_CODE for a code that matches nothing', async () => {
    const bed = await setup();
    await bed.newCode();
    await expect(bed.transfer('ZZZZZZZZ')).rejects.toMatchObject({
      code: 'INVALID_TRANSFER_CODE',
      kind: 'validation',
    });
  });

  it('refuses a circle of another mosque with 400 CIRCLE_NOT_IN_MOSQUE, leaving the code usable', async () => {
    const bed = await setup();
    const code = await bed.newCode();
    await expect(bed.transfer(code, bed.circleB.id)).rejects.toMatchObject({
      code: 'CIRCLE_NOT_IN_MOSQUE',
      kind: 'validation',
    });
    expect(bed.transferCodes.ofStudent(bed.student.id)[0]?.usedAt).toBeNull();
    expect((await bed.students.findById(bed.student.id))?.currentMosqueId).toBe(bed.mosque.id);
    await expect(bed.transfer(code)).resolves.toBeDefined();
  });

  it('refuses a transfer into the current mosque with 400 SAME_MOSQUE', async () => {
    const bed = await setup();
    const code = await bed.newCode();
    await expect(
      bed.redeem.execute(bed.manager, bed.mosque.id, { code, circleId: bed.circleB.id }),
    ).rejects.toMatchObject({ code: 'SAME_MOSQUE', kind: 'validation' });
  });

  it('refuses an archived target circle (409) and an unknown one (404)', async () => {
    const bed = await setup();
    const code = await bed.newCode();
    await expect(bed.transfer(code, UNKNOWN_ID)).rejects.toMatchObject({
      code: 'CIRCLE_NOT_FOUND',
    });
    await bed.archive(bed.otherCircle);
    await expect(bed.transfer(code)).rejects.toMatchObject({ code: 'CIRCLE_ARCHIVED' });
  });

  it('reactivates a deactivated student into the target circle, with a STUDENT revision', async () => {
    const bed = await setup();
    await bed.deactivate.execute(bed.manager, bed.student.id);
    const { code } = await bed.createCode.execute(bed.manager, bed.student.id);
    bed.clock.set(new Date('2026-11-10T08:00:00Z'));
    const moved = await bed.transfer(code);

    expect(moved.toProps()).toMatchObject({
      status: 'ACTIVE',
      currentMosqueId: bed.otherMosque.id,
      currentCircleId: bed.otherCircle.id,
    });
    expect(bed.students.enrollmentsOf(bed.student.id)).toEqual([
      expect.objectContaining({ mosqueId: bed.mosque.id, endedAt: expect.any(Date) }),
      expect.objectContaining({
        circleId: bed.otherCircle.id,
        startedAt: new Date('2026-11-10T08:00:00Z'),
        endedAt: null,
      }),
    ]);
    expect(bed.revisions.rows).toEqual([
      {
        id: expect.any(String),
        entityType: 'STUDENT',
        entityId: bed.student.id,
        editedBy: bed.otherManager.accountId,
        editedAt: new Date('2026-11-10T08:00:00Z'),
        before: { status: 'INACTIVE', currentCircleId: null },
        after: { status: 'ACTIVE', currentCircleId: bed.otherCircle.id },
      },
    ]);
  });

  it('writes no revision for the transfer of an active student', async () => {
    const bed = await setup();
    await bed.transfer(await bed.newCode());
    expect(bed.revisions.rows).toEqual([]);
  });

  it("refuses the family's code once the student is deactivated: 409 TRANSFER_CODE_REVOKED", async () => {
    const bed = await setup();
    const code = await bed.newCode();
    await bed.deactivate.execute(bed.manager, bed.student.id);
    await expect(bed.transfer(code)).rejects.toMatchObject({
      code: 'TRANSFER_CODE_REVOKED',
      kind: 'conflict',
    });
    expect((await bed.students.findById(bed.student.id))?.status).toBe('INACTIVE');
  });

  it('is for the target mosque manager only, before the code is looked at', async () => {
    const bed = await setup();
    const code = await bed.newCode();
    for (const actor of [bed.otherTeacher, bed.manager, bed.guardian]) {
      await expect(bed.transfer(code, bed.otherCircle.id, actor)).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
    }
    await expect(
      bed.redeem.execute(bed.otherManager, UNKNOWN_ID, { code, circleId: bed.otherCircle.id }),
    ).rejects.toMatchObject({ code: 'MOSQUE_NOT_FOUND' });
    expect(bed.transferCodes.ofStudent(bed.student.id)[0]?.usedAt).toBeNull();
  });

  it('refuses a deactivated target mosque with 409 MOSQUE_DEACTIVATED', async () => {
    const bed = await setup();
    const code = await bed.newCode();
    bed.otherMosque.deactivate(bed.clock);
    await bed.mosques.save(bed.otherMosque);
    await expect(bed.transfer(code)).rejects.toMatchObject({ code: 'MOSQUE_DEACTIVATED' });
  });

  it("lets a student leave a deactivated mosque (the old mosque's state does not matter)", async () => {
    const bed = await setup();
    const code = await bed.newCode();
    await bed.deactivateMosque();
    await expect(bed.transfer(code)).resolves.toBeDefined();
  });

  it('gives the old manager the history view and only the old records afterwards', async () => {
    const bed = await setup();
    await bed.transfer(await bed.newCode());
    const { access, manager, otherManager, teacherA, otherTeacher, guardian, student } = bed;
    await expect(access.studentViewScope(manager, student.id)).resolves.toBe('history');
    await expect(access.studentViewScope(otherManager, student.id)).resolves.toBe('current');
    await expect(access.studentViewScope(otherTeacher, student.id)).resolves.toBe('current');
    await expect(access.studentViewScope(teacherA, student.id)).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
    });
    const oldRecord = { studentId: student.id, mosqueId: bed.mosque.id };
    const newRecord = { studentId: student.id, mosqueId: bed.otherMosque.id };
    await expect(access.canViewRecord(manager, oldRecord)).resolves.toBe(true);
    await expect(access.canViewRecord(manager, newRecord)).resolves.toBe(false);
    for (const actor of [otherManager, otherTeacher, guardian]) {
      await expect(access.canViewRecord(actor, oldRecord)).resolves.toBe(true);
      await expect(access.canViewRecord(actor, newRecord)).resolves.toBe(true);
    }
    await expect(access.canViewRecord(teacherA, oldRecord)).resolves.toBe(false);
  });
});
