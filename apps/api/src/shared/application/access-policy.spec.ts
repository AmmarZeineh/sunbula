import type { DomainError } from '../domain/domain-error';
import type {
  AccessReadPort,
  CircleAccess,
  MosqueAccessStatus,
  StudentPlacement,
  TeachingStint,
} from './access-read.port';
import { AccessPolicy } from './access-policy';

interface FakeMosque {
  managerAccountId: string;
  status: MosqueAccessStatus;
}

interface FakeAssignment {
  accountId: string;
  from: Date;
  to: Date | null;
}

// Teacher `former-teacher` handed circle `circle` over to `teacher` at HANDOVER.
const FOUNDED = new Date('2026-09-01T00:00:00Z');
const HANDOVER = new Date('2026-10-01T00:00:00Z');

interface FakeStudent extends StudentPlacement {
  /** Active guardians only; a removed guardian is simply not listed. */
  guardians: string[];
  enrollmentMosqueIds: string[];
}

class FakeAccessRead implements AccessReadPort {
  constructor(
    private readonly admins: string[] = [],
    private readonly mosques: Record<string, FakeMosque> = {},
    private readonly circles: Record<string, CircleAccess> = {},
    private readonly students: Record<string, FakeStudent> = {},
    /** accountId → the only mosque all its roles lie in (absent: not confined anywhere). */
    private readonly confinedTo: Record<string, string> = {},
    /** circleId → who taught it when (`to` exclusive, null while current). */
    private readonly teachers: Record<string, FakeAssignment[]> = {},
  ) {}
  async teachingHistory(circleId: string): Promise<TeachingStint[]> {
    return (this.teachers[circleId] ?? []).map((a) => ({
      accountId: a.accountId,
      startedAt: a.from,
      endedAt: a.to,
    }));
  }
  async isPlatformAdmin(accountId: string): Promise<boolean> {
    return this.admins.includes(accountId);
  }
  async managerOf(mosqueId: string): Promise<string | null> {
    return this.mosques[mosqueId]?.managerAccountId ?? null;
  }
  async mosqueStatus(mosqueId: string): Promise<MosqueAccessStatus | null> {
    return this.mosques[mosqueId]?.status ?? null;
  }
  async circle(circleId: string): Promise<CircleAccess | null> {
    return this.circles[circleId] ?? null;
  }
  async studentPlacement(studentId: string): Promise<StudentPlacement | null> {
    const student = this.students[studentId];
    return student
      ? { currentCircleId: student.currentCircleId, currentMosqueId: student.currentMosqueId }
      : null;
  }
  async isActiveGuardian(studentId: string, accountId: string): Promise<boolean> {
    return this.students[studentId]?.guardians.includes(accountId) ?? false;
  }
  async enrollmentMosqueIds(studentId: string): Promise<string[]> {
    return this.students[studentId]?.enrollmentMosqueIds ?? [];
  }
  async accountRolesConfinedToMosque(accountId: string, mosqueId: string): Promise<boolean> {
    return this.confinedTo[accountId] === mosqueId;
  }
  async accountIsStaff(accountId: string): Promise<boolean> {
    return (
      Object.values(this.mosques).some((m) => m.managerAccountId === accountId) ||
      Object.values(this.circles).some((c) => c.teacherAccountId === accountId)
    );
  }
}

const admin = { accountId: 'admin' };
const someone = { accountId: 'someone' };
const manager = { accountId: 'manager' };
const teacher = { accountId: 'teacher' };
const otherManager = { accountId: 'other-manager' };
const otherTeacher = { accountId: 'other-teacher' };
const oldManager = { accountId: 'old-manager' };
const guardian = { accountId: 'guardian' };
const otherGuardian = { accountId: 'other-guardian' };

async function expectNotAllowed(promise: Promise<unknown>): Promise<void> {
  await expect(promise).rejects.toMatchObject<Partial<DomainError>>({
    code: 'NOT_ALLOWED',
    kind: 'forbidden',
  });
}

async function expectMosqueNotFound(promise: Promise<unknown>): Promise<void> {
  await expect(promise).rejects.toMatchObject<Partial<DomainError>>({
    code: 'MOSQUE_NOT_FOUND',
    kind: 'not_found',
  });
}

describe('AccessPolicy', () => {
  const policy = new AccessPolicy(
    new FakeAccessRead(
      ['admin'],
      {
        active: { managerAccountId: 'manager', status: 'ACTIVE' },
        deactivated: { managerAccountId: 'manager', status: 'DEACTIVATED' },
        other: { managerAccountId: 'other-manager', status: 'ACTIVE' },
        old: { managerAccountId: 'old-manager', status: 'ACTIVE' },
      },
      {
        circle: { mosqueId: 'active', teacherAccountId: 'teacher', status: 'ACTIVE' },
        archived: { mosqueId: 'active', teacherAccountId: 'teacher', status: 'ARCHIVED' },
        'other-circle': { mosqueId: 'other', teacherAccountId: 'other-teacher', status: 'ACTIVE' },
      },
      {
        // Was enrolled in mosque `old` before moving to `active`.
        student: {
          currentCircleId: 'circle',
          currentMosqueId: 'active',
          guardians: ['guardian'],
          enrollmentMosqueIds: ['old', 'active'],
        },
        'other-student': {
          currentCircleId: 'other-circle',
          currentMosqueId: 'other',
          guardians: ['other-guardian'],
          enrollmentMosqueIds: ['other'],
        },
        // Deactivated: left its circle, stays visible to its last mosque.
        inactive: {
          currentCircleId: null,
          currentMosqueId: 'active',
          guardians: ['guardian'],
          enrollmentMosqueIds: ['active'],
        },
      },
      { guardian: 'active', teacher: 'active', 'fresh-account': 'active' },
      {
        circle: [
          { accountId: 'former-teacher', from: FOUNDED, to: HANDOVER },
          { accountId: 'teacher', from: HANDOVER, to: null },
        ],
        archived: [{ accountId: 'teacher', from: FOUNDED, to: null }],
      },
    ),
  );

  it('lets a platform admin pass assertPlatformAdmin', async () => {
    await expect(policy.assertPlatformAdmin(admin)).resolves.toBeUndefined();
  });

  it('rejects a non-admin with NOT_ALLOWED', async () => {
    await expectNotAllowed(policy.assertPlatformAdmin(someone));
  });

  describe('assertAdminMayInvite', () => {
    it.each(['someone', 'manager', 'teacher', 'guardian', 'unknown'])(
      'allows any account that is not a platform admin (%s)',
      async (accountId) => {
        await expect(policy.assertAdminMayInvite(accountId)).resolves.toBeUndefined();
      },
    );

    it('refuses a platform admin account with NOT_ALLOWED', async () => {
      await expectNotAllowed(policy.assertAdminMayInvite('admin'));
    });
  });

  describe('assertManagerOf', () => {
    it('lets the current manager pass, also while the mosque is deactivated (reads)', async () => {
      await expect(policy.assertManagerOf(manager, 'active')).resolves.toBeUndefined();
      await expect(policy.assertManagerOf(manager, 'deactivated')).resolves.toBeUndefined();
    });

    it.each([someone, admin])('rejects a non-manager with NOT_ALLOWED (%o)', async (actor) => {
      await expectNotAllowed(policy.assertManagerOf(actor, 'active'));
    });

    it('answers MOSQUE_NOT_FOUND for an unknown mosque', async () => {
      await expectMosqueNotFound(policy.assertManagerOf(manager, 'missing'));
    });
  });

  describe('isManagerOf', () => {
    it('is true only for the current manager, also while the mosque is deactivated', async () => {
      await expect(policy.isManagerOf(manager, 'active')).resolves.toBe(true);
      await expect(policy.isManagerOf(manager, 'deactivated')).resolves.toBe(true);
      await expect(policy.isManagerOf(teacher, 'active')).resolves.toBe(false);
      await expect(policy.isManagerOf(admin, 'active')).resolves.toBe(false);
      await expect(policy.isManagerOf(manager, 'missing')).resolves.toBe(false);
    });
  });

  describe('assertMosqueWritable', () => {
    it('passes for an active mosque', async () => {
      await expect(policy.assertMosqueWritable('active')).resolves.toBeUndefined();
    });

    it('rejects a deactivated mosque with 409 MOSQUE_DEACTIVATED', async () => {
      await expect(policy.assertMosqueWritable('deactivated')).rejects.toMatchObject<
        Partial<DomainError>
      >({ code: 'MOSQUE_DEACTIVATED', kind: 'conflict' });
    });

    it('answers MOSQUE_NOT_FOUND for an unknown mosque', async () => {
      await expectMosqueNotFound(policy.assertMosqueWritable('missing'));
    });
  });

  describe('assertCanTeach', () => {
    it.each([teacher, manager])(
      'lets the teacher and the mosque manager pass (%o)',
      async (actor) => {
        await expect(policy.assertCanTeach(actor, 'circle')).resolves.toBeUndefined();
      },
    );

    it.each([someone, admin, { accountId: 'other-manager' }])(
      'rejects anyone else with NOT_ALLOWED, platform admins included (%o)',
      async (actor) => {
        await expectNotAllowed(policy.assertCanTeach(actor, 'circle'));
      },
    );

    it('rejects an archived circle with 409 CIRCLE_ARCHIVED', async () => {
      await expect(policy.assertCanTeach(teacher, 'archived')).rejects.toMatchObject<
        Partial<DomainError>
      >({ code: 'CIRCLE_ARCHIVED', kind: 'conflict' });
    });

    it('does not reveal an archived circle to an outsider', async () => {
      await expectNotAllowed(policy.assertCanTeach(someone, 'archived'));
    });

    it('answers CIRCLE_NOT_FOUND for an unknown circle', async () => {
      await expect(policy.assertCanTeach(teacher, 'missing')).rejects.toMatchObject<
        Partial<DomainError>
      >({ code: 'CIRCLE_NOT_FOUND', kind: 'not_found' });
    });
  });

  describe('assertCanReadCircle', () => {
    it.each([teacher, manager])(
      'lets the teacher and the mosque manager read an active circle (%o)',
      async (actor) => {
        await expect(policy.assertCanReadCircle(actor, 'circle')).resolves.toBeUndefined();
      },
    );

    it("lets the mosque's manager read an archived circle; its teacher gets CIRCLE_ARCHIVED", async () => {
      await expect(policy.assertCanReadCircle(manager, 'archived')).resolves.toBeUndefined();
      await expect(policy.assertCanReadCircle(teacher, 'archived')).rejects.toMatchObject<
        Partial<DomainError>
      >({ code: 'CIRCLE_ARCHIVED', kind: 'conflict' });
    });

    it.each([someone, admin, otherManager, otherTeacher])(
      'rejects anyone else with NOT_ALLOWED, without revealing an archived circle (%o)',
      async (actor) => {
        await expectNotAllowed(policy.assertCanReadCircle(actor, 'circle'));
        await expectNotAllowed(policy.assertCanReadCircle(actor, 'archived'));
      },
    );

    it('answers CIRCLE_NOT_FOUND for an unknown circle', async () => {
      await expect(policy.assertCanReadCircle(manager, 'missing')).rejects.toMatchObject<
        Partial<DomainError>
      >({ code: 'CIRCLE_NOT_FOUND', kind: 'not_found' });
    });
  });

  describe('recordingAccess', () => {
    const before = new Date(HANDOVER.getTime() - 1);
    const formerTeacher = { accountId: 'former-teacher' };

    it('tells, per instant, whether the actor taught the circle then (the handover is the new teacher)', async () => {
      const access = await policy.recordingAccess(formerTeacher, 'circle');
      expect(access).toMatchObject({ mosqueId: 'active', isArchived: false, isManager: false });
      expect(access.mayRecordAt(before)).toBe(true);
      expect(access.mayRecordAt(HANDOVER)).toBe(false);
      expect(access.wasTeacherOf('teacher', HANDOVER)).toBe(true);
      expect(access.wasTeacherOf('teacher', before)).toBe(false);
      expect((await policy.recordingAccess(teacher, 'circle')).actorTaughtAt(HANDOVER)).toBe(true);
    });

    it("lets the mosque's manager record at any instant, as a non-teacher", async () => {
      const access = await policy.recordingAccess(manager, 'circle');
      expect(access.isManager).toBe(true);
      expect(access.mayRecordAt(FOUNDED)).toBe(true);
      expect(access.actorTaughtAt(FOUNDED)).toBe(false);
    });

    it('reports an archived circle instead of refusing, so retries can be answered', async () => {
      await expect(policy.recordingAccess(teacher, 'archived')).resolves.toMatchObject({
        isArchived: true,
      });
    });

    it.each([someone, admin, otherManager, otherTeacher, guardian])(
      'rejects anyone who never taught the circle and does not manage it (%o)',
      async (actor) => {
        await expectNotAllowed(policy.recordingAccess(actor, 'circle'));
        await expectNotAllowed(policy.recordingAccess(actor, 'archived'));
      },
    );

    it('answers CIRCLE_NOT_FOUND for an unknown circle', async () => {
      await expect(policy.recordingAccess(manager, 'missing')).rejects.toMatchObject<
        Partial<DomainError>
      >({ code: 'CIRCLE_NOT_FOUND', kind: 'not_found' });
    });
  });

  describe('assertCanViewStudent', () => {
    it.each([
      ['an active guardian', guardian],
      ['the manager of the current mosque', manager],
      ['the teacher of the current circle', teacher],
      ['the manager of a mosque in the enrollment history', oldManager],
    ])('lets %s pass', async (_who, actor) => {
      await expect(policy.assertCanViewStudent(actor, 'student')).resolves.toBeUndefined();
    });

    it.each([
      ['an unrelated account', someone],
      ['a platform admin', admin],
      ['the manager of another mosque', otherManager],
      ['the teacher of a circle in another mosque', otherTeacher],
      ['the guardian of another child', otherGuardian],
    ])('rejects %s with NOT_ALLOWED', async (_who, actor) => {
      await expectNotAllowed(policy.assertCanViewStudent(actor, 'student'));
    });

    it('answers STUDENT_NOT_FOUND for an unknown student', async () => {
      await expect(policy.assertCanViewStudent(manager, 'missing')).rejects.toMatchObject<
        Partial<DomainError>
      >({ code: 'STUDENT_NOT_FOUND', kind: 'not_found' });
    });

    it('keeps a deactivated student visible to its guardian and last mosque, not its old teacher', async () => {
      await expect(policy.assertCanViewStudent(guardian, 'inactive')).resolves.toBeUndefined();
      await expect(policy.assertCanViewStudent(manager, 'inactive')).resolves.toBeUndefined();
      await expectNotAllowed(policy.assertCanViewStudent(teacher, 'inactive'));
    });
  });

  describe('studentViewScope', () => {
    it.each([guardian, manager, teacher])('is current for current access (%o)', async (actor) => {
      await expect(policy.studentViewScope(actor, 'student')).resolves.toBe('current');
    });

    it("is history for a former mosque's manager", async () => {
      await expect(policy.studentViewScope(oldManager, 'student')).resolves.toBe('history');
    });

    it('rejects outsiders and unknown students like assertCanViewStudent', async () => {
      await expectNotAllowed(policy.studentViewScope(otherManager, 'student'));
      await expect(policy.studentViewScope(manager, 'missing')).rejects.toMatchObject<
        Partial<DomainError>
      >({ code: 'STUDENT_NOT_FOUND' });
    });
  });

  describe('assertCurrentViewOfStudent', () => {
    it('passes for current access, refuses the history view and outsiders', async () => {
      for (const actor of [guardian, manager, teacher]) {
        await expect(policy.assertCurrentViewOfStudent(actor, 'student')).resolves.toBeUndefined();
      }
      await expectNotAllowed(policy.assertCurrentViewOfStudent(oldManager, 'student'));
      await expectNotAllowed(policy.assertCurrentViewOfStudent(otherManager, 'student'));
    });
  });

  describe('reissueInviteDecision', () => {
    const active = (accountId: string) => ({ accountId, hasPassword: true });
    const pending = (accountId: string) => ({ accountId, hasPassword: false });

    async function expectAlreadyActive(promise: Promise<unknown>): Promise<void> {
      await expect(promise).rejects.toMatchObject<Partial<DomainError>>({
        code: 'ACCOUNT_ALREADY_ACTIVE',
        kind: 'conflict',
      });
    }

    it('issues for a passwordless account confined to the mosque, to teacher or manager', async () => {
      for (const actor of [teacher, manager]) {
        await expect(
          policy.reissueInviteDecision(actor, pending('guardian'), 'active'),
        ).resolves.toBe('issue');
      }
    });

    it('withholds from a teacher a passwordless co-teacher of the mosque; the manager gets it', async () => {
      await expect(
        policy.reissueInviteDecision({ accountId: 'other' }, pending('teacher'), 'active'),
      ).resolves.toBe('withhold');
      await expect(
        policy.reissueInviteDecision(manager, pending('teacher'), 'active'),
      ).resolves.toBe('issue');
    });

    it('withholds for a passwordless admin or account with roles elsewhere', async () => {
      for (const target of ['admin', 'other-teacher', 'unknown']) {
        await expect(
          policy.reissueInviteDecision(manager, pending(target), 'active'),
        ).resolves.toBe('withhold');
      }
    });

    it('refuses everyone for an account with a password: resets go through the admin', async () => {
      for (const actor of [manager, teacher, otherManager]) {
        for (const target of ['guardian', 'teacher', 'admin', 'other-teacher', 'unknown']) {
          await expectAlreadyActive(policy.reissueInviteDecision(actor, active(target), 'active'));
        }
      }
    });
  });

  describe('mayInviteNewRoleHolder', () => {
    it('lets the manager invite an account whose existing roles all lie in the mosque', async () => {
      for (const target of ['guardian', 'teacher', 'fresh-account']) {
        await expect(policy.mayInviteNewRoleHolder(manager, target, 'active')).resolves.toBe(true);
      }
    });

    it('lets a teacher invite only accounts with no roles or guardian roles in the mosque', async () => {
      await expect(policy.mayInviteNewRoleHolder(teacher, 'fresh-account', 'active')).resolves.toBe(
        true,
      );
      await expect(policy.mayInviteNewRoleHolder(teacher, 'guardian', 'active')).resolves.toBe(
        true,
      );
      await expect(policy.mayInviteNewRoleHolder(teacher, 'teacher', 'active')).resolves.toBe(
        false,
      );
    });

    it('refuses everyone for an admin or an account with roles in another mosque', async () => {
      for (const actor of [manager, teacher]) {
        await expect(policy.mayInviteNewRoleHolder(actor, 'admin', 'active')).resolves.toBe(false);
        await expect(policy.mayInviteNewRoleHolder(actor, 'other-teacher', 'active')).resolves.toBe(
          false,
        );
      }
    });
  });

  describe('assertCanReleaseStudent', () => {
    it('passes for the manager of the current mosque', async () => {
      await expect(policy.assertCanReleaseStudent(manager, 'student')).resolves.toBeUndefined();
    });

    it.each([
      ['an active guardian', guardian],
      ['the teacher of the current circle', teacher],
      ['the manager of a former mosque', oldManager],
      ['the manager of another mosque', otherManager],
      ['the guardian of another child', otherGuardian],
      ['a platform admin', admin],
    ])('rejects %s with NOT_ALLOWED', async (_who, actor) => {
      await expectNotAllowed(policy.assertCanReleaseStudent(actor, 'student'));
    });

    it('answers STUDENT_NOT_FOUND for an unknown student', async () => {
      await expect(policy.assertCanReleaseStudent(manager, 'missing')).rejects.toMatchObject<
        Partial<DomainError>
      >({ code: 'STUDENT_NOT_FOUND', kind: 'not_found' });
    });
  });

  describe('isMosqueDeactivated', () => {
    it('tells the status, 404 MOSQUE_NOT_FOUND for an unknown mosque', async () => {
      await expect(policy.isMosqueDeactivated('active')).resolves.toBe(false);
      await expect(policy.isMosqueDeactivated('deactivated')).resolves.toBe(true);
      await expect(policy.isMosqueDeactivated('missing')).rejects.toMatchObject<
        Partial<DomainError>
      >({ code: 'MOSQUE_NOT_FOUND', kind: 'not_found' });
    });
  });

  describe('canViewRecord', () => {
    const currentRecord = { studentId: 'student', mosqueId: 'active' };
    const oldRecord = { studentId: 'student', mosqueId: 'old' };

    it.each([guardian, manager, teacher])(
      'lets guardian, current manager and current teacher see records from any mosque (%o)',
      async (actor) => {
        await expect(policy.canViewRecord(actor, currentRecord)).resolves.toBe(true);
        await expect(policy.canViewRecord(actor, oldRecord)).resolves.toBe(true);
      },
    );

    it("lets the old mosque's manager see only the records made in their mosque", async () => {
      await expect(policy.canViewRecord(oldManager, oldRecord)).resolves.toBe(true);
      await expect(policy.canViewRecord(oldManager, currentRecord)).resolves.toBe(false);
    });

    it.each([someone, admin, otherManager, otherTeacher, otherGuardian])(
      'denies anyone else (%o)',
      async (actor) => {
        await expect(policy.canViewRecord(actor, currentRecord)).resolves.toBe(false);
        await expect(policy.canViewRecord(actor, oldRecord)).resolves.toBe(false);
      },
    );

    it('denies the old teacher of a deactivated student', async () => {
      await expect(
        policy.canViewRecord(teacher, { studentId: 'inactive', mosqueId: 'active' }),
      ).resolves.toBe(false);
      await expect(
        policy.canViewRecord(manager, { studentId: 'inactive', mosqueId: 'active' }),
      ).resolves.toBe(true);
    });

    it('denies everyone for an unknown student', async () => {
      await expect(
        policy.canViewRecord(manager, { studentId: 'missing', mosqueId: 'active' }),
      ).resolves.toBe(false);
    });
  });
});
