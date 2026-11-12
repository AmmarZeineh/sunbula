jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { FixedClock } from '../../../../test/support/fixed-clock';
import { UNKNOWN_ID, studentsTestBed } from '../../../../test/support/students-test-bed';
import { GetStudentUseCase } from './get-student.use-case';
import { ListCircleStudentsUseCase } from './list-circle-students.use-case';
import { ListMosqueStudentsUseCase } from './list-mosque-students.use-case';
import { MoveStudentUseCase } from './move-student.use-case';
import { ReactivateStudentUseCase } from './reactivate-student.use-case';
import { UpdateStudentUseCase } from './update-student.use-case';

async function setup() {
  const bed = await studentsTestBed();
  const { revisions } = bed;
  return {
    ...bed,
    get: new GetStudentUseCase(bed.access, bed.students, bed.guardianships),
    listCircle: new ListCircleStudentsUseCase(bed.access, bed.students),
    listMosque: new ListMosqueStudentsUseCase(bed.access, bed.students),
    update: new UpdateStudentUseCase(bed.access, bed.students),
    move: new MoveStudentUseCase(bed.access, bed.students, bed.circles, bed.clock),
    reactivate: new ReactivateStudentUseCase(
      bed.access,
      bed.students,
      bed.guardianships,
      bed.circles,
      revisions,
      bed.clock,
    ),
  };
}

describe('student management use cases', () => {
  describe('GetStudentUseCase', () => {
    it('returns the student with its active guardians to a guardian', async () => {
      const { get, seedStudent, accountIdOf } = await setup();
      const student = await seedStudent(['+963944000100', '+963944000101']);
      const guardian = { accountId: await accountIdOf('+963944000100') };
      const detail = await get.execute(guardian, student.id);
      expect(detail.scope).toBe('current');
      if (detail.scope !== 'current') return;
      expect(detail.student.id).toBe(student.id);
      expect(detail.guardians.map((g) => [g.phone, g.fullName])).toEqual([
        ['+963944000100', 'Guardian'],
        ['+963944000101', 'Guardian'],
      ]);
    });

    it('forbids the guardian of another child and a teacher in another mosque', async () => {
      const { get, seedStudent, accountIdOf, otherTeacher } = await setup();
      const child = await seedStudent(['+963944000100']);
      await seedStudent(['+963944000101']);
      const otherParent = { accountId: await accountIdOf('+963944000101') };
      for (const actor of [otherParent, otherTeacher]) {
        await expect(get.execute(actor, child.id)).rejects.toMatchObject({ code: 'NOT_ALLOWED' });
      }
    });

    it("gives a former mosque's manager the history view: no guardians, no placement", async () => {
      const { get, students, seedStudent, otherManager, otherCircle, otherMosque } = await setup();
      const student = await seedStudent();
      students.enrollments.set('past', {
        id: '00000000-0000-7000-8000-000000000001',
        studentId: student.id,
        circleId: otherCircle.id,
        mosqueId: otherMosque.id,
        startedAt: new Date('2026-01-01T00:00:00Z'),
        endedAt: new Date('2026-06-01T00:00:00Z'),
      });
      const view = await get.execute(otherManager, student.id);
      expect(view).toEqual({ scope: 'history', student: expect.anything() });
    });

    it('answers STUDENT_NOT_FOUND for an unknown id', async () => {
      const { get, manager } = await setup();
      await expect(get.execute(manager, UNKNOWN_ID)).rejects.toMatchObject({
        code: 'STUDENT_NOT_FOUND',
      });
    });
  });

  it('locks the circle a student is placed in (create, move)', async () => {
    const { move, circles, seedStudent, circleA, circleB, manager } = await setup();
    const student = await seedStudent();
    await move.execute(manager, student.id, circleB.id);
    expect(circles.lockedIds).toEqual([circleA.id, circleB.id]);
  });

  it('locks the circle before the student (Circle → Student) on move and reactivate', async () => {
    const { move, deactivate, reactivate, lockLog, seedStudent, circleB, manager } = await setup();
    const student = await seedStudent();
    lockLog.length = 0;
    await move.execute(manager, student.id, circleB.id);
    expect(lockLog).toEqual([`circle:${circleB.id}`, `student:${student.id}`]);
    await deactivate.execute(manager, student.id);
    lockLog.length = 0;
    await reactivate.execute(manager, student.id, circleB.id);
    expect(lockLog).toEqual([`circle:${circleB.id}`, `student:${student.id}`]);
  });

  it('locks the student row on every write', async () => {
    const { update, move, deactivate, reactivate, students, seedStudent, circleB, manager } =
      await setup();
    const student = await seedStudent();
    await update.execute(manager, student.id, { fullName: 'Ali' });
    await move.execute(manager, student.id, circleB.id);
    await deactivate.execute(manager, student.id);
    await reactivate.execute(manager, student.id, circleB.id);
    expect(students.lockedIds).toEqual([student.id, student.id, student.id, student.id]);
  });

  describe('lists', () => {
    it("lists a circle's students to its teacher and the manager, not to another teacher", async () => {
      const { listCircle, seedStudent, circleA, teacherA, teacherB, manager } = await setup();
      const first = await seedStudent();
      const second = await seedStudent();
      for (const actor of [teacherA, manager]) {
        const ids = (await listCircle.execute(actor, circleA.id)).map((s) => s.id);
        expect(ids).toEqual([first.id, second.id]);
      }
      await expect(listCircle.execute(teacherB, circleA.id)).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
    });

    it("lists the mosque's students, deactivated ones included, to its manager only", async () => {
      const { listMosque, deactivate, seedStudent, mosque, manager, teacherA, otherManager } =
        await setup();
      const active = await seedStudent();
      const inactive = await seedStudent();
      await deactivate.execute(manager, inactive.id);
      const listed = await listMosque.execute(manager, mosque.id);
      expect(listed.map((s) => [s.id, s.status])).toEqual([
        [active.id, 'ACTIVE'],
        [inactive.id, 'INACTIVE'],
      ]);
      for (const actor of [teacherA, otherManager]) {
        await expect(listMosque.execute(actor, mosque.id)).rejects.toMatchObject({
          code: 'NOT_ALLOWED',
        });
      }
    });
  });

  describe('UpdateStudentUseCase', () => {
    it("lets the circle's teacher and the manager rename, not another teacher", async () => {
      const { update, students, seedStudent, teacherA, teacherB, manager } = await setup();
      const student = await seedStudent();
      await update.execute(teacherA, student.id, { fullName: ' Omar Ali ' });
      await update.execute(manager, student.id, { fullName: 'Omar Ali Hasan' });
      expect((await students.findById(student.id))?.fullName).toBe('Omar Ali Hasan');
      await expect(update.execute(teacherB, student.id, { fullName: 'X' })).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
    });

    it('patch updates gender only', async () => {
      const { update, students, seedStudent, teacherA } = await setup();
      const student = await seedStudent();
      const updated = await update.execute(teacherA, student.id, { gender: 'FEMALE' });
      expect(updated.toProps()).toMatchObject({ fullName: 'Omar', gender: 'FEMALE' });
      expect((await students.findById(student.id))?.gender).toBe('FEMALE');
    });

    it('refuses a deactivated student and a deactivated mosque', async () => {
      const { update, deactivate, seedStudent, manager, deactivateMosque } = await setup();
      const inactive = await seedStudent();
      await deactivate.execute(manager, inactive.id);
      for (const change of [{ fullName: 'X' }, { gender: 'FEMALE' as const }]) {
        await expect(update.execute(manager, inactive.id, change)).rejects.toMatchObject({
          code: 'STUDENT_INACTIVE',
        });
      }
      const student = await seedStudent();
      await deactivateMosque();
      await expect(update.execute(manager, student.id, { gender: 'FEMALE' })).rejects.toMatchObject(
        { code: 'MOSQUE_DEACTIVATED' },
      );
    });
  });

  describe('MoveStudentUseCase', () => {
    it('moves within the mosque, ending the old enrollment and opening a new one', async () => {
      const { access, students, circles, seedStudent, circleA, circleB, manager, mosque } =
        await setup();
      const student = await seedStudent();
      const later = new FixedClock(new Date('2026-11-20T08:00:00Z'));
      const move = new MoveStudentUseCase(access, students, circles, later);
      const result = await move.execute(manager, student.id, circleB.id);
      expect(result.currentCircleId).toBe(circleB.id);
      expect(students.enrollmentsOf(student.id)).toEqual([
        expect.objectContaining({
          circleId: circleA.id,
          mosqueId: mosque.id,
          endedAt: later.now(),
        }),
        expect.objectContaining({
          circleId: circleB.id,
          mosqueId: mosque.id,
          startedAt: later.now(),
          endedAt: null,
        }),
      ]);
    });

    it('is manager-only: the teacher of the circle gets 403', async () => {
      const { move, seedStudent, circleB, teacherA } = await setup();
      const student = await seedStudent();
      await expect(move.execute(teacherA, student.id, circleB.id)).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
    });

    it('refuses a circle of another mosque (400), an archived (409) or unknown (404) circle', async () => {
      const { move, seedStudent, otherCircle, circleB, manager, archive } = await setup();
      const student = await seedStudent();
      await expect(move.execute(manager, student.id, otherCircle.id)).rejects.toMatchObject({
        code: 'CIRCLE_NOT_IN_MOSQUE',
        kind: 'validation',
      });
      await expect(move.execute(manager, student.id, UNKNOWN_ID)).rejects.toMatchObject({
        code: 'CIRCLE_NOT_FOUND',
      });
      await archive(circleB);
      await expect(move.execute(manager, student.id, circleB.id)).rejects.toMatchObject({
        code: 'CIRCLE_ARCHIVED',
      });
    });

    it('treats a move to the current circle as a no-op and refuses a deactivated student', async () => {
      const { move, deactivate, students, seedStudent, circleA, circleB, manager } = await setup();
      const student = await seedStudent();
      await move.execute(manager, student.id, circleA.id);
      expect(students.enrollmentsOf(student.id)).toHaveLength(1);
      await deactivate.execute(manager, student.id);
      await expect(move.execute(manager, student.id, circleB.id)).rejects.toMatchObject({
        code: 'STUDENT_INACTIVE',
      });
    });
  });

  describe('DeactivateStudentUseCase', () => {
    it('ends the enrollment, clears the circle, keeps the mosque; idempotent', async () => {
      const { deactivate, students, seedStudent, manager, mosque } = await setup();
      const student = await seedStudent();
      await deactivate.execute(manager, student.id);
      const again = await deactivate.execute(manager, student.id);
      expect(again.toProps()).toMatchObject({
        status: 'INACTIVE',
        currentCircleId: null,
        currentMosqueId: mosque.id,
      });
      expect(students.enrollmentsOf(student.id)).toEqual([
        expect.objectContaining({ endedAt: expect.any(Date) }),
      ]);
    });

    it('is manager-only and refused while the mosque is deactivated', async () => {
      const { deactivate, seedStudent, teacherA, manager, deactivateMosque } = await setup();
      const student = await seedStudent();
      await expect(deactivate.execute(teacherA, student.id)).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
      await deactivateMosque();
      await expect(deactivate.execute(manager, student.id)).rejects.toMatchObject({
        code: 'MOSQUE_DEACTIVATED',
      });
    });

    it('answers STUDENT_NOT_FOUND for an unknown id', async () => {
      const { deactivate, manager } = await setup();
      await expect(deactivate.execute(manager, UNKNOWN_ID)).rejects.toMatchObject({
        code: 'STUDENT_NOT_FOUND',
      });
    });
  });

  describe('ReactivateStudentUseCase', () => {
    async function inactiveSetup() {
      const bed = await setup();
      const student = await bed.seedStudent(['+963944000100']);
      await bed.deactivate.execute(bed.manager, student.id);
      return { ...bed, student };
    }

    it('opens an enrollment in the circle, records the change and returns the detail', async () => {
      const { access, students, guardianships, circles, revisions, student, circleB, manager } =
        await inactiveSetup();
      const later = new FixedClock(new Date('2026-11-20T08:00:00Z'));
      const reactivate = new ReactivateStudentUseCase(
        access,
        students,
        guardianships,
        circles,
        revisions,
        later,
      );
      const detail = await reactivate.execute(manager, student.id, circleB.id);

      expect(detail.student.toProps()).toMatchObject({
        status: 'ACTIVE',
        currentCircleId: circleB.id,
      });
      expect(detail.guardians.map((g) => g.phone)).toEqual(['+963944000100']);
      const stored = await students.findById(student.id);
      expect(stored?.toProps()).toMatchObject({ status: 'ACTIVE', currentCircleId: circleB.id });
      expect(students.enrollmentsOf(student.id)).toEqual([
        expect.objectContaining({ endedAt: expect.any(Date) }),
        expect.objectContaining({ circleId: circleB.id, startedAt: later.now(), endedAt: null }),
      ]);
      expect(revisions.rows).toEqual([
        {
          id: expect.any(String),
          entityType: 'STUDENT',
          entityId: student.id,
          editedBy: manager.accountId,
          editedAt: later.now(),
          before: { status: 'INACTIVE', currentCircleId: null },
          after: { status: 'ACTIVE', currentCircleId: circleB.id },
        },
      ]);
      expect(circles.lockedIds.at(-1)).toBe(circleB.id);
    });

    it('is for the manager of its last mosque only', async () => {
      const bed = await inactiveSetup();
      const guardian = { accountId: await bed.accountIdOf('+963944000100') };
      for (const actor of [bed.teacherA, bed.otherManager, guardian]) {
        await expect(
          bed.reactivate.execute(actor, bed.student.id, bed.circleA.id),
        ).rejects.toMatchObject({ code: 'NOT_ALLOWED' });
      }
      expect(bed.revisions.rows).toEqual([]);
    });

    it('refuses an active student with 409 STUDENT_ALREADY_ACTIVE', async () => {
      const { reactivate, revisions, seedStudent, circleB, manager } = await setup();
      const student = await seedStudent();
      await expect(reactivate.execute(manager, student.id, circleB.id)).rejects.toMatchObject({
        code: 'STUDENT_ALREADY_ACTIVE',
        kind: 'conflict',
      });
      expect(revisions.rows).toEqual([]);
    });

    it('refuses a circle of another mosque (400), an archived (409) or unknown (404) circle', async () => {
      const { reactivate, student, otherCircle, circleB, manager, archive } = await inactiveSetup();
      await expect(reactivate.execute(manager, student.id, otherCircle.id)).rejects.toMatchObject({
        code: 'CIRCLE_NOT_IN_MOSQUE',
        kind: 'validation',
      });
      await expect(reactivate.execute(manager, student.id, UNKNOWN_ID)).rejects.toMatchObject({
        code: 'CIRCLE_NOT_FOUND',
      });
      await archive(circleB);
      await expect(reactivate.execute(manager, student.id, circleB.id)).rejects.toMatchObject({
        code: 'CIRCLE_ARCHIVED',
      });
    });

    it('is refused while the mosque is deactivated and for an unknown student', async () => {
      const { reactivate, student, circleA, manager, deactivateMosque } = await inactiveSetup();
      await expect(reactivate.execute(manager, UNKNOWN_ID, circleA.id)).rejects.toMatchObject({
        code: 'STUDENT_NOT_FOUND',
      });
      await deactivateMosque();
      await expect(reactivate.execute(manager, student.id, circleA.id)).rejects.toMatchObject({
        code: 'MOSQUE_DEACTIVATED',
      });
    });
  });
});
