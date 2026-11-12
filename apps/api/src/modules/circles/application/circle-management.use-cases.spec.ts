jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { UNKNOWN_ID, circlesTestBed } from '../../../../test/support/circles-test-bed';
import { FixedClock } from '../../../../test/support/fixed-clock';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { Circle } from '../domain/circle';
import { ArchiveCircleUseCase } from './archive-circle.use-case';
import { AssignTeacherUseCase } from './assign-teacher.use-case';
import { IssueTeacherInviteUseCase } from './issue-teacher-invite.use-case';
import { ListCirclesUseCase } from './list-circles.use-case';
import { UpdateCircleUseCase } from './update-circle.use-case';

const teacher = (teacherPhone: string, teacherName = 'Bilal Haddad') => ({
  teacherPhone,
  teacherName,
});

function setup() {
  const bed = circlesTestBed();
  return {
    ...bed,
    update: new UpdateCircleUseCase(bed.access, bed.circles, bed.profiles),
    assign: new AssignTeacherUseCase(
      bed.access,
      bed.circles,
      bed.resolver,
      bed.profiles,
      bed.teacherAssignments,
      bed.clock,
    ),
    archive: new ArchiveCircleUseCase(bed.access, bed.circles, bed.profiles, bed.clock),
    invite: new IssueTeacherInviteUseCase(
      bed.access,
      bed.circles,
      bed.issueInvite,
      bed.accountStatus,
    ),
    list: new ListCirclesUseCase(bed.access, bed.circles, bed.profiles),
  };
}

describe('circle management use cases', () => {
  it('updates name and schedule, leaving omitted fields as they were', async () => {
    const { update, circles, manager, seedCircle } = setup();
    const circle = await seedCircle();
    await update.execute(manager, circle.id, { scheduleDays: [6, 3] });
    const updated = await update.execute(manager, circle.id, { name: ' Renamed ' });
    expect(updated.circle.toProps()).toMatchObject({ name: 'Renamed', scheduleDays: [3, 6] });
    expect(updated.teacher).toEqual({
      accountId: circle.teacherAccountId,
      phone: '+963944000010',
      fullName: null,
      hasPassword: false,
    });
    expect((await circles.findById(circle.id))?.toProps()).toMatchObject({
      name: 'Renamed',
      scheduleDays: [3, 6],
    });
  });

  it('moves the circle to another teacher, returning an invite only for a new account', async () => {
    const { assign, accounts, manager, seedCircle } = setup();
    const circle = await seedCircle();
    const toManager = await assign.execute(manager, circle.id, teacher('0944 000 001'));
    expect(toManager).toEqual({
      circle: expect.objectContaining({ teacherAccountId: manager.accountId }),
      teacher: {
        accountId: manager.accountId,
        phone: '+963944000001',
        fullName: 'Bilal Haddad',
        hasPassword: true,
      },
    });
    const toNew = await assign.execute(manager, circle.id, teacher('+963944000099'));
    const created = await accounts.findByPhone(PhoneNumber.parse('+963944000099'));
    expect(toNew.circle.teacherAccountId).toBe(created?.id);
    expect(created?.fullName).toBe('Bilal Haddad');
    expect(toNew.invite?.whatsappUrl).toMatch(/^https:\/\/wa\.me\/963944000099\?/);
    expect(await accounts.findById(circle.teacherAccountId)).not.toBeNull();
  });

  it('keeps the teacher history: each handover ends the open assignment and opens the next', async () => {
    const { assign, teacherAssignments, manager, seedCircle, clock } = setup();
    const circle = await seedCircle();
    const founded = clock.now();
    const handover = new Date('2026-11-20T08:00:00Z');
    clock.set(handover);
    await assign.execute(manager, circle.id, teacher('0944 000 001'));
    // Assigning the current teacher again changes nothing.
    clock.set(new Date('2026-11-21T08:00:00Z'));
    await assign.execute(manager, circle.id, teacher('0944 000 001'));
    expect(teacherAssignments.historyOf(circle.id)).toEqual([
      expect.objectContaining({
        accountId: circle.teacherAccountId,
        startedAt: founded,
        endedAt: handover,
      }),
      expect.objectContaining({ accountId: manager.accountId, startedAt: handover, endedAt: null }),
    ]);
  });

  it('archives idempotently and then refuses changes with CIRCLE_ARCHIVED', async () => {
    const {
      archive,
      update,
      assign,
      invite,
      access,
      circles,
      profiles,
      clock,
      manager,
      seedCircle,
    } = setup();
    const circle = await seedCircle();
    const first = await archive.execute(manager, circle.id);
    const later = new FixedClock(new Date('2026-12-01T00:00:00Z'));
    const again = await new ArchiveCircleUseCase(access, circles, profiles, later).execute(
      manager,
      circle.id,
    );
    expect(first.circle.archivedAt).toEqual(clock.now());
    expect(again.circle.archivedAt).toEqual(clock.now());
    expect(again.teacher.accountId).toBe(circle.teacherAccountId);
    for (const attempt of [
      update.execute(manager, circle.id, {}),
      update.execute(manager, circle.id, { name: 'X' }),
      assign.execute(manager, circle.id, teacher('+963944000001')),
      invite.execute(manager, circle.id),
    ]) {
      await expect(attempt).rejects.toMatchObject({ code: 'CIRCLE_ARCHIVED', kind: 'conflict' });
    }
  });

  it('reissues the teacher invite, revoking the previous one', async () => {
    const { invite, invites, manager, seedCircle } = setup();
    const circle = await seedCircle();
    const first = await invite.execute(manager, circle.id);
    const second = await invite.execute(manager, circle.id);
    expect(second).toMatchObject({ code: expect.any(String) });
    expect(second).not.toEqual(first);
    expect([...invites.byId.values()].filter((i) => !i.revokedAt)).toHaveLength(1);
  });

  describe('a passwordless teacher who holds roles in another mosque (unredeemed manager)', () => {
    async function pendingManagerElsewhere(bed: ReturnType<typeof setup>) {
      const account = bed.accounts.add(PhoneNumber.parse('+963944000077'));
      await bed.addMosque('Elsewhere', account.id);
      const original = await bed.issueInvite.issue(account.id, 'admin');
      return { account, original };
    }

    it('assigning them withholds the code and keeps their open invite', async () => {
      const bed = setup();
      const { account } = await pendingManagerElsewhere(bed);
      const circle = await bed.seedCircle();
      const result = await bed.assign.execute(bed.manager, circle.id, teacher('+963944000077'));
      expect(result).toEqual({
        circle: expect.objectContaining({ teacherAccountId: account.id }),
        teacher: expect.objectContaining({ accountId: account.id }),
        inviteWithheld: true,
      });
      expect(await bed.invites.findActiveByAccount(account.id)).not.toBeNull();
    });

    it('reissuing their teacher invite is withheld too', async () => {
      const bed = setup();
      const { account } = await pendingManagerElsewhere(bed);
      const circle = await bed.seedCircle('Theirs', '+963944000077');
      const before = await bed.invites.findActiveByAccount(account.id);
      await expect(bed.invite.execute(bed.manager, circle.id)).resolves.toEqual({
        inviteWithheld: true,
      });
      expect((await bed.invites.findActiveByAccount(account.id))?.id).toBe(before?.id);
    });
  });

  it('locks the circle row on every manager write', async () => {
    const { update, archive, circles, manager, seedCircle } = setup();
    const circle = await seedCircle();
    await update.execute(manager, circle.id, { name: 'Locked' });
    await archive.execute(manager, circle.id);
    expect(circles.lockedIds).toEqual([circle.id, circle.id]);
  });

  it('refuses to archive a circle that still has active students (409 CIRCLE_HAS_STUDENTS)', async () => {
    const { archive, circles, manager, seedCircle } = setup();
    const circle = await seedCircle();
    circles.activeStudentsIn = async (id) => id === circle.id;
    await expect(archive.execute(manager, circle.id)).rejects.toMatchObject({
      code: 'CIRCLE_HAS_STUDENTS',
      kind: 'conflict',
    });
    expect((await circles.findById(circle.id))?.isActive).toBe(true);
  });

  describe('teacher invite for a teacher who already has a password (an account reset)', () => {
    const alreadyActive = { code: 'ACCOUNT_ALREADY_ACTIVE', kind: 'conflict' };

    it('is refused even when all of the teacher roles lie in the mosque (admin only)', async () => {
      const { invite, accounts, manager, seedCircle } = setup();
      accounts.add(PhoneNumber.parse('+963944000020'), 'hashed:pw');
      const circle = await seedCircle('Mine', '+963944000020');
      await expect(invite.execute(manager, circle.id)).rejects.toMatchObject(alreadyActive);
    });

    it('is refused for a teacher who also teaches in another mosque, or a platform admin', async () => {
      const { invite, accounts, circles, clock, manager, otherMosque, seedCircle } = setup();
      const teacher = accounts.add(PhoneNumber.parse('+963944000021'), 'hashed:pw');
      const shared = await seedCircle('Shared', '+963944000021');
      await circles.save(
        Circle.create(
          {
            mosqueId: otherMosque.id,
            name: 'Elsewhere',
            teacherAccountId: teacher.id,
            scheduleDays: [1],
          },
          clock,
        ),
      );
      await expect(invite.execute(manager, shared.id)).rejects.toMatchObject(alreadyActive);

      const admin = accounts.add(PhoneNumber.parse('+963944000022'), 'hashed:pw');
      admin.promoteToPlatformAdmin();
      const adminCircle = await seedCircle('Admin teaches', '+963944000022');
      await expect(invite.execute(manager, adminCircle.id)).rejects.toMatchObject(alreadyActive);
    });

    it("is refused for the manager's own account when they also manage another mosque", async () => {
      const { invite, addMosque, manager, seedCircle } = setup();
      const circle = await seedCircle('Taught by the manager', '+963944000001');
      await addMosque('Second', manager.accountId);
      await expect(invite.execute(manager, circle.id)).rejects.toMatchObject(alreadyActive);
    });
  });

  it('lists active circles, and archived ones on request; reads pass on a deactivated mosque', async () => {
    const { list, archive, manager, mosque, seedCircle, deactivateMosque } = setup();
    const a = await seedCircle('A');
    const b = await seedCircle('B');
    await archive.execute(manager, b.id);
    await deactivateMosque();
    const ids = async (includeArchived: boolean) =>
      (await list.execute(manager, mosque.id, includeArchived)).map(({ circle, teacher }) => [
        circle.id,
        teacher.phone,
      ]);
    expect(await ids(false)).toEqual([[a.id, '+963944000010']]);
    expect(await ids(true)).toEqual([
      [a.id, '+963944000010'],
      [b.id, '+963944000010'],
    ]);
  });

  it.each(['update', 'assign', 'archive', 'invite'] as const)(
    '%s: CIRCLE_NOT_FOUND, NOT_ALLOWED for other managers, MOSQUE_DEACTIVATED',
    async (name) => {
      const bed = setup();
      const circle = await bed.seedCircle();
      const run = (actor: { accountId: string }, id: string): Promise<unknown> => {
        switch (name) {
          case 'update':
            return bed.update.execute(actor, id, { name: 'X' });
          case 'assign':
            return bed.assign.execute(actor, id, teacher('+963944000001'));
          case 'archive':
            return bed.archive.execute(actor, id);
          case 'invite':
            return bed.invite.execute(actor, id);
        }
      };
      await expect(run(bed.manager, UNKNOWN_ID)).rejects.toMatchObject({
        code: 'CIRCLE_NOT_FOUND',
        kind: 'not_found',
      });
      await expect(run(bed.otherManager, circle.id)).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
      await bed.deactivateMosque();
      await expect(run(bed.manager, circle.id)).rejects.toMatchObject({
        code: 'MOSQUE_DEACTIVATED',
      });
      expect((await bed.circles.findById(circle.id))?.toProps()).toEqual(circle.toProps());
    },
  );
});
