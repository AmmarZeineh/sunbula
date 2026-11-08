jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { UNKNOWN_ID, asNew, studentsTestBed } from '../../../../test/support/students-test-bed';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { AddGuardianUseCase } from './add-guardian.use-case';
import { DeactivateStudentUseCase } from './deactivate-student.use-case';
import { IssueGuardianInviteUseCase } from './issue-guardian-invite.use-case';
import { RemoveGuardianUseCase } from './remove-guardian.use-case';

// Teachers in the test bed have passwords.
const PHONE_OF_TEACHER_B = '+963944000011';
const PHONE_OF_OTHER_TEACHER = '+963944000012';

const guardian = (phone: string, name = 'Fatima Saleh') => ({ phone, name });

async function setup() {
  const bed = await studentsTestBed();
  return {
    ...bed,
    add: new AddGuardianUseCase(
      bed.access,
      bed.students,
      bed.guardianships,
      bed.accounts,
      bed.resolver,
      bed.clock,
    ),
    remove: new RemoveGuardianUseCase(bed.access, bed.students, bed.guardianships, bed.clock),
    invite: new IssueGuardianInviteUseCase(
      bed.access,
      bed.students,
      bed.guardianships,
      bed.issueInvite,
      bed.accountStatus,
    ),
    deactivate: new DeactivateStudentUseCase(bed.access, bed.students, bed.clock),
  };
}

describe('guardian use cases', () => {
  describe('AddGuardianUseCase', () => {
    it('adds a guardian with an invite for a new number, without one for an active account', async () => {
      const { add, accounts, guardianships, seedStudent, teacherA } = await setup();
      const student = await seedStudent();
      const fresh = await add.execute(teacherA, student.id, guardian('0944 000 300'));
      expect(fresh.invite?.whatsappUrl).toMatch(/^https:\/\/wa\.me\/963944000300\?/);
      expect((await accounts.findByPhone(PhoneNumber.parse('+963944000300')))?.fullName).toBe(
        'Fatima Saleh',
      );
      const active = accounts.add(PhoneNumber.parse('+963944000301'), 'hashed:pw');
      active.rename('Huda Saleh');
      expect(await add.execute(teacherA, student.id, guardian('+963944000301'))).toEqual({});
      expect(active.fullName).toBe('Huda Saleh');
      expect(await guardianships.countActive(student.id)).toBe(3);
    });

    it('is idempotent for an active guardian: no second row, no new invite', async () => {
      const { add, guardianships, invites, seedStudent, teacherA } = await setup();
      const student = await seedStudent(['+963944000100']);
      const invitesBefore = invites.byId.size;
      expect(await add.execute(teacherA, student.id, guardian('0944 000 100'))).toEqual({});
      expect(await guardianships.countActive(student.id)).toBe(1);
      expect(invites.byId.size).toBe(invitesBefore);
    });

    it('caps a student at four guardians', async () => {
      const { add, seedStudent, teacherA } = await setup();
      const student = await seedStudent(['+963944000100', '+963944000101', '+963944000102']);
      await add.execute(teacherA, student.id, guardian('+963944000103'));
      await expect(
        add.execute(teacherA, student.id, guardian('+963944000104')),
      ).rejects.toMatchObject({
        code: 'TOO_MANY_GUARDIANS',
      });
    });

    it('forbids a teacher of another circle and a guardian; refuses an inactive student', async () => {
      const { add, deactivate, seedStudent, accountIdOf, teacherB, manager } = await setup();
      const student = await seedStudent(['+963944000100']);
      const parent = { accountId: await accountIdOf('+963944000100') };
      for (const actor of [teacherB, parent]) {
        await expect(
          add.execute(actor, student.id, guardian('+963944000300')),
        ).rejects.toMatchObject({
          code: 'NOT_ALLOWED',
        });
      }
      await deactivate.execute(manager, student.id);
      await expect(
        add.execute(manager, student.id, guardian('+963944000300')),
      ).rejects.toMatchObject({
        code: 'STUDENT_INACTIVE',
      });
    });

    it('lets the manager add a guardian; refused while the mosque is deactivated', async () => {
      const { add, seedStudent, manager, deactivateMosque } = await setup();
      const student = await seedStudent();
      await add.execute(manager, student.id, guardian('+963944000300'));
      await deactivateMosque();
      await expect(
        add.execute(manager, student.id, guardian('+963944000301')),
      ).rejects.toMatchObject({
        code: 'MOSQUE_DEACTIVATED',
      });
    });
  });

  describe('a passwordless guardian who holds roles in another mosque (unredeemed manager)', () => {
    const PENDING = '+963944000077';

    async function pendingManagerElsewhere(bed: Awaited<ReturnType<typeof setup>>) {
      const account = bed.accounts.add(PhoneNumber.parse(PENDING));
      await bed.addMosque('Elsewhere', account.id);
      const original = await bed.issueInvite.issue(account.id, 'admin');
      return { account, original };
    }

    it('creating a student with them withholds their code and keeps their open invite', async () => {
      const bed = await setup();
      const { account } = await pendingManagerElsewhere(bed);
      const before = await bed.invites.findActiveByAccount(account.id);
      const { student, invites } = asNew(
        await bed.create.execute(bed.teacherA, bed.circleA.id, {
          fullName: 'Omar',
          guardians: [guardian(PENDING), guardian('+963944000400')],
        }),
      );
      expect(invites).toEqual([
        { phone: PENDING, inviteWithheld: true },
        { phone: '+963944000400', invite: expect.objectContaining({ code: expect.any(String) }) },
      ]);
      expect(await bed.guardianships.findActive(student.id, account.id)).not.toBeNull();
      expect((await bed.invites.findActiveByAccount(account.id))?.id).toBe(before?.id);
    });

    it('adding them as guardian, and reissuing their invite, are withheld too', async () => {
      const bed = await setup();
      const { account } = await pendingManagerElsewhere(bed);
      const before = await bed.invites.findActiveByAccount(account.id);
      const student = await bed.seedStudent();
      await expect(bed.add.execute(bed.teacherA, student.id, guardian(PENDING))).resolves.toEqual({
        inviteWithheld: true,
      });
      for (const actor of [bed.teacherA, bed.manager]) {
        await expect(bed.invite.execute(actor, student.id, account.id)).resolves.toEqual({
          inviteWithheld: true,
        });
      }
      expect((await bed.invites.findActiveByAccount(account.id))?.id).toBe(before?.id);
    });
  });

  describe('a passwordless co-teacher of the same mosque (unredeemed)', () => {
    const CO_TEACHER = '+963944000078';

    async function coTeacher(bed: Awaited<ReturnType<typeof setup>>) {
      const { teacher } = await bed.addCircle(bed.mosque.id, 'C', CO_TEACHER, false);
      await bed.issueInvite.issue(teacher.accountId, bed.manager.accountId);
      const account = await bed.accounts.findById(teacher.accountId);
      if (!account) throw new Error('co-teacher missing');
      return account;
    }

    it('is withheld from a teacher adding them as guardian, issued to the manager', async () => {
      const bed = await setup();
      const account = await coTeacher(bed);
      const before = await bed.invites.findActiveByAccount(account.id);
      const student = await bed.seedStudent();
      await expect(
        bed.add.execute(bed.teacherA, student.id, guardian(CO_TEACHER)),
      ).resolves.toEqual({
        inviteWithheld: true,
      });
      expect((await bed.invites.findActiveByAccount(account.id))?.id).toBe(before?.id);

      const other = await bed.seedStudent();
      const byManager = await bed.add.execute(bed.manager, other.id, guardian(CO_TEACHER));
      expect(byManager.invite?.code).toEqual(expect.any(String));
    });

    it('withholds a teacher reissue, issues a manager reissue (locking the account)', async () => {
      const bed = await setup();
      const account = await coTeacher(bed);
      const student = await bed.seedStudent();
      await bed.add.execute(bed.manager, student.id, guardian(CO_TEACHER));
      bed.accounts.lockedIds.length = 0;
      await expect(bed.invite.execute(bed.teacherA, student.id, account.id)).resolves.toEqual({
        inviteWithheld: true,
      });
      await expect(bed.invite.execute(bed.manager, student.id, account.id)).resolves.toMatchObject({
        code: expect.any(String),
      });
      expect(bed.accounts.lockedIds).toEqual([account.id, account.id, account.id]);
    });
  });

  it('locks the student row on every guardian write', async () => {
    const { add, remove, invite, students, seedStudent, accountIdOf, teacherA } = await setup();
    const student = await seedStudent(['+963944000100']);
    await add.execute(teacherA, student.id, guardian('+963944000300'));
    await remove.execute(teacherA, student.id, await accountIdOf('+963944000300'));
    await invite.execute(teacherA, student.id, await accountIdOf('+963944000100'));
    expect(students.lockedIds).toEqual([student.id, student.id, student.id]);
  });

  describe('RemoveGuardianUseCase', () => {
    it('removes a guardian (keeping the row) so they lose access; re-adding makes a new row', async () => {
      const { remove, add, access, guardianships, seedStudent, accountIdOf, teacherA } =
        await setup();
      const student = await seedStudent(['+963944000100', '+963944000101']);
      const leaving = { accountId: await accountIdOf('+963944000101') };
      await access.assertCanViewStudent(leaving, student.id);

      await remove.execute(teacherA, student.id, leaving.accountId);

      await expect(access.assertCanViewStudent(leaving, student.id)).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
      const rows = [...guardianships.rows.values()].filter(
        (g) => g.accountId === leaving.accountId,
      );
      expect(rows).toEqual([expect.objectContaining({ removedAt: expect.any(Date) })]);

      await add.execute(teacherA, student.id, guardian('+963944000101'));
      expect(
        [...guardianships.rows.values()].filter((g) => g.accountId === leaving.accountId),
      ).toHaveLength(2);
    });

    it('refuses to remove the only guardian (409 LAST_GUARDIAN)', async () => {
      const { remove, seedStudent, accountIdOf, teacherA } = await setup();
      const student = await seedStudent(['+963944000100']);
      await expect(
        remove.execute(teacherA, student.id, await accountIdOf('+963944000100')),
      ).rejects.toMatchObject({ code: 'LAST_GUARDIAN', kind: 'conflict' });
    });

    it('answers GUARDIAN_NOT_FOUND for an account that is not an active guardian', async () => {
      const { remove, seedStudent, teacherA } = await setup();
      const student = await seedStudent();
      await expect(remove.execute(teacherA, student.id, UNKNOWN_ID)).rejects.toMatchObject({
        code: 'GUARDIAN_NOT_FOUND',
        kind: 'not_found',
      });
    });

    it('lets the manager remove a guardian of a deactivated student, not its old teacher', async () => {
      const { remove, deactivate, seedStudent, accountIdOf, teacherA, manager } = await setup();
      const student = await seedStudent(['+963944000100', '+963944000101']);
      await deactivate.execute(manager, student.id);
      const guardianId = await accountIdOf('+963944000101');
      await expect(remove.execute(teacherA, student.id, guardianId)).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
      await expect(remove.execute(manager, student.id, guardianId)).resolves.toBeUndefined();
    });
  });

  describe('IssueGuardianInviteUseCase', () => {
    it('reissues a guardian invite, revoking the previous one', async () => {
      const { invite, invites, seedStudent, accountIdOf, teacherA } = await setup();
      const student = await seedStudent(['+963944000100']);
      const guardianId = await accountIdOf('+963944000100');
      const first = await invite.execute(teacherA, student.id, guardianId);
      const second = await invite.execute(teacherA, student.id, guardianId);
      expect(second).toMatchObject({ code: expect.any(String) });
      expect(second).not.toEqual(first);
      const open = [...invites.byId.values()].filter(
        (i) => i.accountId === guardianId && !i.revokedAt,
      );
      expect(open).toHaveLength(1);
    });

    describe('for a guardian who already has a password (an account reset)', () => {
      const alreadyActive = { code: 'ACCOUNT_ALREADY_ACTIVE', kind: 'conflict' };

      it('refuses the teacher, even for a guardian confined to the mosque', async () => {
        const { invite, seedStudent, teacherA, teacherB } = await setup();
        const student = await seedStudent([PHONE_OF_TEACHER_B]);
        await expect(
          invite.execute(teacherA, student.id, teacherB.accountId),
        ).rejects.toMatchObject(alreadyActive);
      });

      it('refuses the manager too, even for a guardian whose roles all lie in the mosque', async () => {
        const { invite, seedStudent, manager, teacherB } = await setup();
        const student = await seedStudent([PHONE_OF_TEACHER_B]);
        await expect(invite.execute(manager, student.id, teacherB.accountId)).rejects.toMatchObject(
          alreadyActive,
        );
      });

      it('refuses the manager for an account with a password and no other role (takeover)', async () => {
        const { invite, accounts, seedStudent, manager } = await setup();
        const former = accounts.add(PhoneNumber.parse('+963944000501'), 'hashed:pw');
        const dummy = await seedStudent(['+963944000501'], manager);
        await expect(invite.execute(manager, dummy.id, former.id)).rejects.toMatchObject(
          alreadyActive,
        );
      });

      it('refuses the manager for a teacher of another mosque or a platform admin', async () => {
        const { invite, accounts, seedStudent, manager, otherTeacher } = await setup();
        const admin = accounts.add(PhoneNumber.parse('+963944000999'), 'hashed:pw');
        admin.promoteToPlatformAdmin();
        const student = await seedStudent([PHONE_OF_OTHER_TEACHER, '+963944000999']);
        for (const accountId of [otherTeacher.accountId, admin.id]) {
          await expect(invite.execute(manager, student.id, accountId)).rejects.toMatchObject(
            alreadyActive,
          );
        }
      });

      it('refuses the manager for a guardian of a child in another mosque', async () => {
        const { invite, accounts, seedStudent, manager, otherTeacher, otherCircle } = await setup();
        accounts.add(PhoneNumber.parse('+963944000500'), 'hashed:pw');
        const here = await seedStudent(['+963944000500']);
        await seedStudent(['+963944000500'], otherTeacher, otherCircle.id);
        const parent = await accounts.findByPhone(PhoneNumber.parse('+963944000500'));
        await expect(invite.execute(manager, here.id, parent?.id ?? '')).rejects.toMatchObject(
          alreadyActive,
        );
      });
    });

    it('answers GUARDIAN_NOT_FOUND for a non-guardian and 403 for another teacher', async () => {
      const { invite, seedStudent, accountIdOf, teacherA, teacherB } = await setup();
      const student = await seedStudent(['+963944000100']);
      await expect(invite.execute(teacherA, student.id, teacherB.accountId)).rejects.toMatchObject({
        code: 'GUARDIAN_NOT_FOUND',
      });
      await expect(
        invite.execute(teacherB, student.id, await accountIdOf('+963944000100')),
      ).rejects.toMatchObject({ code: 'NOT_ALLOWED' });
    });
  });
});
