jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import {
  InMemoryAttendance,
  InMemoryRevisions,
  InMemoryRoster,
  InMemorySessions,
  RecordingOutbox,
} from '../../../../test/support/attendance-fakes';
import { FixedClock } from '../../../../test/support/fixed-clock';
import { UNKNOWN_ID, studentsTestBed } from '../../../../test/support/students-test-bed';
import type { Actor } from '../../../shared/application/actor';
import { GetSessionSheetUseCase } from './get-session-sheet.use-case';
import { GetTodaySessionUseCase } from './get-today-session.use-case';
import { ListCircleSessionsUseCase } from './list-circle-sessions.use-case';
import { ListStudentAttendanceUseCase } from './list-student-attendance.use-case';
import { OpenSessionUseCase } from './open-session.use-case';
import { SaveAttendanceUseCase } from './save-attendance.use-case';

// 23:30 in Damascus on Wednesday 2026-11-04.
const WEDNESDAY_LATE = new Date('2026-11-04T20:30:00Z');

async function setup() {
  const bed = await studentsTestBed();
  // Students join well before the sessions under test.
  bed.clock.set(new Date('2026-10-01T09:00:00Z'));
  const student = await bed.seedStudent(['+963944000100']);
  const classmate = await bed.seedStudent(['+963944000101']);
  const guardian: Actor = { accountId: await bed.accountIdOf('+963944000100') };
  const circle = await bed.circles.findById(bed.circleA.id);
  circle?.reschedule([3]);
  if (circle) await bed.circles.save(circle);
  bed.clock.set(WEDNESDAY_LATE);

  const sessions = new InMemorySessions();
  const records = new InMemoryAttendance(sessions);
  const revisions = new InMemoryRevisions();
  const outbox = new RecordingOutbox();
  const roster = new InMemoryRoster(bed.students);
  const open = new OpenSessionUseCase(bed.access, bed.circles, sessions, bed.clock);
  const save = new SaveAttendanceUseCase(
    bed.access,
    sessions,
    records,
    roster,
    revisions,
    outbox,
    bed.clock,
  );
  return {
    ...bed,
    student,
    classmate,
    guardian,
    sessions,
    records,
    revisions,
    outbox,
    open,
    save,
    today: new GetTodaySessionUseCase(
      bed.access,
      bed.circles,
      sessions,
      records,
      roster,
      bed.clock,
    ),
    list: new ListStudentAttendanceUseCase(bed.access, records),
    sheet: new GetSessionSheetUseCase(bed.access, bed.circles, sessions, records, roster),
    sessionList: new ListCircleSessionsUseCase(bed.access, sessions),
    later(hours: number) {
      bed.clock.set(new Date(bed.clock.now().getTime() + hours * 3_600_000));
    },
  };
}

describe('attendance use cases', () => {
  describe('GetTodaySessionUseCase', () => {
    it('at 2026-11-04T20:30Z today is 2026-11-04 (Wednesday) and scheduled for [3]', async () => {
      const { today, teacherA, circleA, student, classmate } = await setup();
      const result = await today.execute(teacherA, circleA.id);
      expect(result.date.iso).toBe('2026-11-04');
      expect(result.scheduled).toBe(true);
      expect(result.session).toBeNull();
      expect(result.students).toEqual([
        { id: student.id, fullName: 'Omar' },
        { id: classmate.id, fullName: 'Omar' },
      ]);
    });

    it('at 2026-11-04T21:30Z today is 2026-11-05', async () => {
      const { today, teacherA, circleA, clock } = await setup();
      clock.set(new Date('2026-11-04T21:30:00Z'));
      const result = await today.execute(teacherA, circleA.id);
      expect(result.date.iso).toBe('2026-11-05');
      expect(result.scheduled).toBe(false);
    });

    it("shows today's session and each recorded status; a moved-out student disappears", async () => {
      const { today, open, save, teacherA, circleA, circleB, student, classmate, students, clock } =
        await setup();
      const session = await open.execute(teacherA, circleA.id);
      await save.execute(teacherA, session.id, [{ studentId: student.id, status: 'LATE' }]);
      const result = await today.execute(teacherA, circleA.id);
      expect(result.session?.id).toBe(session.id);
      expect(result.students).toEqual([
        { id: student.id, fullName: 'Omar', status: 'LATE' },
        { id: classmate.id, fullName: 'Omar' },
      ]);
      const moved = await students.findById(classmate.id);
      moved?.moveTo({ id: circleB.id, mosqueId: circleB.mosqueId, isActive: true }, clock);
      if (moved) await students.save(moved);
      expect((await today.execute(teacherA, circleA.id)).students.map((s) => s.id)).toEqual([
        student.id,
      ]);
    });

    it('lets the manager read, forbids other teachers and guardians', async () => {
      const { today, manager, teacherB, otherManager, guardian, circleA } = await setup();
      await expect(today.execute(manager, circleA.id)).resolves.toBeDefined();
      for (const actor of [teacherB, otherManager, guardian]) {
        await expect(today.execute(actor, circleA.id)).rejects.toMatchObject({
          code: 'NOT_ALLOWED',
        });
      }
      await expect(today.execute(manager, UNKNOWN_ID)).rejects.toMatchObject({
        code: 'CIRCLE_NOT_FOUND',
      });
    });
  });

  describe('OpenSessionUseCase', () => {
    it('opens today (Damascus) by default as SCHEDULED, snapshotting the mosque, under the circle lock', async () => {
      const { open, teacherA, circleA, mosque, clock, circles } = await setup();
      const session = await open.execute(teacherA, circleA.id);
      expect(session.toProps()).toEqual({
        id: expect.any(String),
        circleId: circleA.id,
        mosqueId: mosque.id,
        date: '2026-11-04',
        kind: 'SCHEDULED',
        openedBy: teacherA.accountId,
        openedAt: clock.now(),
      });
      expect(circles.lockedIds).toContain(circleA.id);
    });

    it('opening the same date twice returns the same session id', async () => {
      const { open, teacherA, manager, circleA, sessions } = await setup();
      const first = await open.execute(teacherA, circleA.id, '2026-11-02');
      const again = await open.execute(manager, circleA.id, '2026-11-02');
      expect(again.id).toBe(first.id);
      expect(first.kind).toBe('EXTRA');
      expect(sessions.rows.size).toBe(1);
    });

    it('opening 8 days ago → 400 SESSION_DATE_OUT_OF_RANGE', async () => {
      const { open, teacherA, circleA, sessions } = await setup();
      await expect(open.execute(teacherA, circleA.id, '2026-10-27')).rejects.toMatchObject({
        code: 'SESSION_DATE_OUT_OF_RANGE',
        kind: 'validation',
      });
      await expect(open.execute(teacherA, circleA.id, '2026-11-05')).rejects.toMatchObject({
        code: 'SESSION_DATE_OUT_OF_RANGE',
      });
      await expect(open.execute(teacherA, circleA.id, '2026-10-28')).resolves.toBeDefined();
      expect(sessions.rows.size).toBe(1);
    });

    it('rejects an impossible date → 400 INVALID_DATE', async () => {
      const { open, teacherA, circleA } = await setup();
      await expect(open.execute(teacherA, circleA.id, '2026-02-30')).rejects.toMatchObject({
        code: 'INVALID_DATE',
      });
    });

    it('forbids other teachers, other mosques and guardians; 404 for an unknown circle', async () => {
      const { open, teacherB, otherManager, guardian, teacherA, circleA } = await setup();
      for (const actor of [teacherB, otherManager, guardian]) {
        await expect(open.execute(actor, circleA.id)).rejects.toMatchObject({
          code: 'NOT_ALLOWED',
        });
      }
      await expect(open.execute(teacherA, UNKNOWN_ID)).rejects.toMatchObject({
        code: 'CIRCLE_NOT_FOUND',
      });
    });

    it('refuses a deactivated mosque → MOSQUE_DEACTIVATED and an archived circle → CIRCLE_ARCHIVED', async () => {
      const { open, teacherA, circleB, teacherB, circleA, archive, mosques, mosque } =
        await setup();
      await archive(circleB); // circle B has no students
      await expect(open.execute(teacherB, circleB.id)).rejects.toMatchObject({
        code: 'CIRCLE_ARCHIVED',
      });
      const stored = await mosques.findById(mosque.id);
      stored?.deactivate(new FixedClock(new Date('2026-11-04T00:00:00Z')));
      if (stored) await mosques.save(stored);
      await expect(open.execute(teacherA, circleA.id)).rejects.toMatchObject({
        code: 'MOSQUE_DEACTIVATED',
      });
    });
  });

  describe('SaveAttendanceUseCase', () => {
    it('creates records snapshotting the mosque, in request order, under the session lock', async () => {
      const { open, save, teacherA, circleA, student, classmate, mosque, clock, sessions } =
        await setup();
      const session = await open.execute(teacherA, circleA.id);
      const saved = await save.execute(teacherA, session.id, [
        { studentId: classmate.id, status: 'PRESENT' },
        { studentId: student.id, status: 'EXCUSED' },
      ]);
      expect(saved.map((r) => r.toProps())).toEqual([
        {
          id: expect.any(String),
          sessionId: session.id,
          studentId: classmate.id,
          mosqueId: mosque.id,
          status: 'PRESENT',
          recordedBy: teacherA.accountId,
          recordedAt: clock.now(),
          updatedAt: clock.now(),
          arrivedAt: clock.now(),
          clientRecordId: null,
        },
        expect.objectContaining({ studentId: student.id, status: 'EXCUSED' }),
      ]);
      expect(sessions.lockedIds).toEqual([session.id]);
    });

    it('marking ABSENT enqueues exactly one ABSENCE_RECORDED; re-saving ABSENT enqueues none', async () => {
      const { open, save, teacherA, circleA, student, outbox, revisions, records } = await setup();
      const session = await open.execute(teacherA, circleA.id);
      const body = [{ studentId: student.id, status: 'ABSENT' as const }];
      const [first] = await save.execute(teacherA, session.id, body);
      const [again] = await save.execute(teacherA, session.id, body);
      expect(again?.toProps()).toEqual(first?.toProps());
      expect(outbox.events).toEqual([
        {
          type: 'ABSENCE_RECORDED',
          payload: {
            studentId: student.id,
            sessionId: session.id,
            circleId: circleA.id,
            date: '2026-11-04',
          },
        },
      ]);
      expect(revisions.rows).toEqual([]);
      expect(records.rows.size).toBe(1);
    });

    it('a correction into ABSENT enqueues; out of ABSENT and between others does not', async () => {
      const { open, save, teacherA, circleA, student, outbox } = await setup();
      const session = await open.execute(teacherA, circleA.id);
      const mark = (status: 'PRESENT' | 'ABSENT' | 'LATE') =>
        save.execute(teacherA, session.id, [{ studentId: student.id, status }]);
      await mark('PRESENT');
      await mark('LATE');
      expect(outbox.events).toHaveLength(0);
      await mark('ABSENT');
      expect(outbox.events).toHaveLength(1);
      await mark('PRESENT');
      expect(outbox.events).toHaveLength(1);
    });

    it('teacher edits own attendance after 25h → 403 EDIT_WINDOW_CLOSED; manager can; revision row written', async () => {
      const { open, save, teacherA, manager, circleA, student, revisions, records, later, clock } =
        await setup();
      const session = await open.execute(teacherA, circleA.id);
      const [record] = await save.execute(teacherA, session.id, [
        { studentId: student.id, status: 'PRESENT' },
      ]);
      later(23);
      await save.execute(teacherA, session.id, [{ studentId: student.id, status: 'LATE' }]);
      expect(revisions.rows).toHaveLength(1);
      later(2);
      await expect(
        save.execute(teacherA, session.id, [{ studentId: student.id, status: 'ABSENT' }]),
      ).rejects.toMatchObject({ code: 'EDIT_WINDOW_CLOSED', kind: 'forbidden' });
      expect(records.rows.get(record?.id ?? '')?.status).toBe('LATE');
      // Re-sending the unchanged status is not an edit, so the closed window does not matter.
      await expect(
        save.execute(teacherA, session.id, [{ studentId: student.id, status: 'LATE' }]),
      ).resolves.toHaveLength(1);

      const [corrected] = await save.execute(manager, session.id, [
        { studentId: student.id, status: 'EXCUSED' },
      ]);
      expect(corrected?.toProps()).toMatchObject({
        id: record?.id,
        status: 'EXCUSED',
        recordedBy: teacherA.accountId,
        recordedAt: record?.toProps().recordedAt,
        updatedAt: clock.now(),
      });
      expect(revisions.rows).toEqual([
        expect.objectContaining({ before: { status: 'PRESENT' }, after: { status: 'LATE' } }),
        {
          id: expect.any(String),
          entityType: 'ATTENDANCE',
          entityId: record?.id,
          editedBy: manager.accountId,
          editedAt: clock.now(),
          before: { status: 'LATE' },
          after: { status: 'EXCUSED' },
        },
      ]);
    });

    it('another teacher of the mosque cannot edit a record they did not make', async () => {
      const { open, save, manager, teacherA, circleA, student } = await setup();
      const session = await open.execute(manager, circleA.id);
      await save.execute(manager, session.id, [{ studentId: student.id, status: 'PRESENT' }]);
      // teacherA teaches the circle but did not record it: only the recorder or the manager.
      await expect(
        save.execute(teacherA, session.id, [{ studentId: student.id, status: 'LATE' }]),
      ).rejects.toMatchObject({ code: 'NOT_ALLOWED' });
    });

    it('student not in circle → 400 STUDENT_NOT_IN_CIRCLE', async () => {
      const { open, save, seedStudent, teacherA, teacherB, circleA, circleB, student, records } =
        await setup();
      const elsewhere = await seedStudent(['+963944000102'], teacherB, circleB.id);
      const session = await open.execute(teacherA, circleA.id);
      for (const studentId of [elsewhere.id, UNKNOWN_ID]) {
        await expect(
          save.execute(teacherA, session.id, [
            { studentId: student.id, status: 'PRESENT' },
            { studentId, status: 'PRESENT' },
          ]),
        ).rejects.toMatchObject({ code: 'STUDENT_NOT_IN_CIRCLE', kind: 'validation' });
      }
      expect(records.rows.size).toBe(0);
    });

    it('uses the enrollment that covered the session date, not the current circle', async () => {
      const { open, save, teacherA, teacherB, circleA, circleB, student, students, clock } =
        await setup();
      const lastWeek = await open.execute(teacherA, circleA.id, '2026-11-01');
      const moved = await students.findById(student.id);
      moved?.moveTo({ id: circleB.id, mosqueId: circleB.mosqueId, isActive: true }, clock);
      if (moved) await students.save(moved);
      // Still in circle A on 2026-11-01; joined circle B only today.
      await expect(
        save.execute(teacherA, lastWeek.id, [{ studentId: student.id, status: 'PRESENT' }]),
      ).resolves.toHaveLength(1);
      const bLastWeek = await open.execute(teacherB, circleB.id, '2026-11-01');
      await expect(
        save.execute(teacherB, bLastWeek.id, [{ studentId: student.id, status: 'PRESENT' }]),
      ).rejects.toMatchObject({ code: 'STUDENT_NOT_IN_CIRCLE' });
      const bToday = await open.execute(teacherB, circleB.id);
      await expect(
        save.execute(teacherB, bToday.id, [{ studentId: student.id, status: 'PRESENT' }]),
      ).resolves.toHaveLength(1);
    });

    it('refuses a new record for an inactive student → 409 STUDENT_INACTIVE, but allows correcting an old one', async () => {
      const { open, save, manager, circleA, student, classmate, students, clock } = await setup();
      const session = await open.execute(manager, circleA.id);
      await save.execute(manager, session.id, [{ studentId: student.id, status: 'PRESENT' }]);
      for (const id of [student.id, classmate.id]) {
        const loaded = await students.findById(id);
        loaded?.deactivate(clock);
        if (loaded) await students.save(loaded);
      }
      await expect(
        save.execute(manager, session.id, [{ studentId: classmate.id, status: 'PRESENT' }]),
      ).rejects.toMatchObject({ code: 'STUDENT_INACTIVE' });
      await expect(
        save.execute(manager, session.id, [{ studentId: student.id, status: 'EXCUSED' }]),
      ).resolves.toHaveLength(1);
    });

    it('a correction into ABSENT for a since-deactivated student still enqueues ABSENCE_RECORDED', async () => {
      // Current behavior: corrections are governed by EditWindow alone, not by student status.
      const { open, save, manager, circleA, student, students, clock, outbox, revisions } =
        await setup();
      const session = await open.execute(manager, circleA.id);
      await save.execute(manager, session.id, [{ studentId: student.id, status: 'PRESENT' }]);
      const loaded = await students.findById(student.id);
      loaded?.deactivate(clock);
      if (loaded) await students.save(loaded);
      await save.execute(manager, session.id, [{ studentId: student.id, status: 'ABSENT' }]);
      expect(outbox.events).toEqual([
        expect.objectContaining({
          type: 'ABSENCE_RECORDED',
          payload: expect.objectContaining({ studentId: student.id }),
        }),
      ]);
      expect(revisions.rows).toHaveLength(1);
    });

    it('a student who transferred away gets no new record from the old mosque → 400 STUDENT_NOT_IN_CIRCLE; corrections stay allowed', async () => {
      const {
        open,
        save,
        teacherA,
        circleA,
        student,
        students,
        otherMosque,
        otherCircle,
        clock,
        outbox,
        records,
      } = await setup();
      const today = await open.execute(teacherA, circleA.id);
      const [record] = await save.execute(teacherA, today.id, [
        { studentId: student.id, status: 'PRESENT' },
      ]);
      const moved = await students.findById(student.id);
      moved?.transferTo(
        otherMosque.id,
        { id: otherCircle.id, mosqueId: otherMosque.id, isActive: true },
        clock,
      );
      if (moved) await students.save(moved);
      // The old enrollment covers last Monday, but the student now belongs to another mosque.
      const backdated = await open.execute(teacherA, circleA.id, '2026-11-02');
      await expect(
        save.execute(teacherA, backdated.id, [{ studentId: student.id, status: 'ABSENT' }]),
      ).rejects.toMatchObject({ code: 'STUDENT_NOT_IN_CIRCLE', kind: 'validation' });
      expect(outbox.events).toEqual([]);
      expect(records.rows.size).toBe(1);
      const [corrected] = await save.execute(teacherA, today.id, [
        { studentId: student.id, status: 'LATE' },
      ]);
      expect(corrected?.toProps()).toMatchObject({ id: record?.id, status: 'LATE' });
    });

    it('refuses a repeated student within one request and stores nothing', async () => {
      const { open, save, teacherA, circleA, student, records } = await setup();
      const session = await open.execute(teacherA, circleA.id);
      await expect(
        save.execute(teacherA, session.id, [
          { studentId: student.id, status: 'PRESENT' },
          { studentId: student.id, status: 'ABSENT' },
        ]),
      ).rejects.toMatchObject({ code: 'VALIDATION_FAILED' });
      expect(records.rows.size).toBe(0);
    });

    it('answers 404 SESSION_NOT_FOUND; forbids other teachers and guardians', async () => {
      const { open, save, teacherA, teacherB, guardian, otherManager, circleA, student } =
        await setup();
      await expect(
        save.execute(teacherA, UNKNOWN_ID, [{ studentId: student.id, status: 'PRESENT' }]),
      ).rejects.toMatchObject({ code: 'SESSION_NOT_FOUND' });
      const session = await open.execute(teacherA, circleA.id);
      for (const actor of [teacherB, guardian, otherManager]) {
        await expect(
          save.execute(actor, session.id, [{ studentId: student.id, status: 'PRESENT' }]),
        ).rejects.toMatchObject({ code: 'NOT_ALLOWED' });
      }
    });
  });

  describe('GetSessionSheetUseCase', () => {
    it("shows yesterday's sheet after the Damascus day rolled over, with each recorded status", async () => {
      const { open, save, sheet, teacherA, circleA, student, classmate, clock } = await setup();
      const session = await open.execute(teacherA, circleA.id);
      await save.execute(teacherA, session.id, [{ studentId: student.id, status: 'LATE' }]);
      clock.set(new Date('2026-11-05T05:00:00Z')); // 08:00 on Thursday in Damascus

      const result = await sheet.execute(teacherA, circleA.id, '2026-11-04');

      expect(result.date.iso).toBe('2026-11-04');
      expect(result.scheduled).toBe(true);
      expect(result.session?.id).toBe(session.id);
      expect(result.students).toEqual([
        { id: student.id, fullName: 'Omar', status: 'LATE' },
        { id: classmate.id, fullName: 'Omar' },
      ]);
    });

    it('shows a date without a session: no session, the roster of that day, no statuses', async () => {
      const { sheet, teacherA, circleA, student, classmate } = await setup();
      const result = await sheet.execute(teacherA, circleA.id, '2026-11-03');
      expect(result.scheduled).toBe(false);
      expect(result.session).toBeNull();
      expect(result.students).toEqual([
        { id: student.id, fullName: 'Omar' },
        { id: classmate.id, fullName: 'Omar' },
      ]);
    });

    it('lists who was in the circle on the date and can still be recorded, or was recorded', async () => {
      const {
        open,
        save,
        sheet,
        seedStudent,
        teacherA,
        circleA,
        circleB,
        student,
        classmate,
        students,
        clock,
      } = await setup();
      const session = await open.execute(teacherA, circleA.id, '2026-11-03');
      await save.execute(teacherA, session.id, [{ studentId: classmate.id, status: 'ABSENT' }]);
      const third = await seedStudent(['+963944000102']); // joins on 2026-11-04
      const fourth = await seedStudent(['+963944000103']);
      clock.set(new Date('2026-11-05T05:00:00Z'));
      // After the date: the student moves within the mosque (still recordable), the classmate
      // and the fourth student are deactivated (only the classmate was recorded).
      const moved = await students.findById(student.id);
      moved?.moveTo({ id: circleB.id, mosqueId: circleB.mosqueId, isActive: true }, clock);
      if (moved) await students.save(moved);
      for (const id of [classmate.id, fourth.id]) {
        const left = await students.findById(id);
        left?.deactivate(clock);
        if (left) await students.save(left);
      }

      const tuesday = await sheet.execute(teacherA, circleA.id, '2026-11-03');
      expect(tuesday.students).toEqual([
        { id: student.id, fullName: 'Omar' },
        { id: classmate.id, fullName: 'Omar', status: 'ABSENT' },
      ]);
      const wednesday = await sheet.execute(teacherA, circleA.id, '2026-11-04');
      expect(wednesday.students.map((s) => s.id)).toEqual([student.id, third.id]);
    });

    it('lets the manager read an archived circle; its teacher gets CIRCLE_ARCHIVED', async () => {
      const { sheet, open, manager, teacherB, circleB, archive } = await setup();
      const session = await open.execute(teacherB, circleB.id);
      await archive(circleB); // circle B has no students
      const result = await sheet.execute(manager, circleB.id, '2026-11-04');
      expect(result.session?.id).toBe(session.id);
      await expect(sheet.execute(teacherB, circleB.id, '2026-11-04')).rejects.toMatchObject({
        code: 'CIRCLE_ARCHIVED',
      });
    });

    it('forbids other teachers, managers and guardians; 404 and 400 INVALID_DATE', async () => {
      const { sheet, manager, teacherB, otherManager, guardian, circleA } = await setup();
      for (const actor of [teacherB, otherManager, guardian]) {
        await expect(sheet.execute(actor, circleA.id, '2026-11-04')).rejects.toMatchObject({
          code: 'NOT_ALLOWED',
        });
      }
      await expect(sheet.execute(manager, UNKNOWN_ID, '2026-11-04')).rejects.toMatchObject({
        code: 'CIRCLE_NOT_FOUND',
      });
      await expect(sheet.execute(manager, circleA.id, '2026-02-30')).rejects.toMatchObject({
        code: 'INVALID_DATE',
      });
    });
  });

  describe('ListCircleSessionsUseCase', () => {
    it("lists the circle's sessions in the range, both ends included, oldest first", async () => {
      const { open, sessionList, teacherA, teacherB, manager, circleA, circleB } = await setup();
      const wed = await open.execute(teacherA, circleA.id);
      const sun = await open.execute(teacherA, circleA.id, '2026-11-01');
      await open.execute(teacherA, circleA.id, '2026-10-31');
      await open.execute(teacherB, circleB.id, '2026-11-02');

      for (const actor of [teacherA, manager]) {
        const listed = await sessionList.execute(actor, circleA.id, '2026-11-01', '2026-11-04');
        expect(listed.map((s) => s.id)).toEqual([sun.id, wed.id]);
      }
      expect(await sessionList.execute(teacherA, circleA.id, '2026-11-05', '2026-11-05')).toEqual(
        [],
      );
    });

    it('allows at most 31 days; a reversed or longer range → 400 INVALID_DATE_RANGE', async () => {
      const { sessionList, teacherA, circleA } = await setup();
      await expect(
        sessionList.execute(teacherA, circleA.id, '2026-10-05', '2026-11-04'),
      ).resolves.toEqual([]);
      for (const [from, to] of [
        ['2026-10-04', '2026-11-04'],
        ['2026-11-04', '2026-11-03'],
      ] as const) {
        await expect(sessionList.execute(teacherA, circleA.id, from, to)).rejects.toMatchObject({
          code: 'INVALID_DATE_RANGE',
          kind: 'validation',
        });
      }
      await expect(
        sessionList.execute(teacherA, circleA.id, '2026-11-31', '2026-12-01'),
      ).rejects.toMatchObject({ code: 'INVALID_DATE' });
    });

    it('uses the read rule: archived circles for the manager only, outsiders refused', async () => {
      const {
        sessionList,
        open,
        archive,
        manager,
        teacherB,
        guardian,
        otherManager,
        circleA,
        circleB,
      } = await setup();
      const session = await open.execute(teacherB, circleB.id);
      await archive(circleB); // circle B has no students
      expect(
        (await sessionList.execute(manager, circleB.id, '2026-11-04', '2026-11-04')).map(
          (s) => s.id,
        ),
      ).toEqual([session.id]);
      await expect(
        sessionList.execute(teacherB, circleB.id, '2026-11-04', '2026-11-04'),
      ).rejects.toMatchObject({ code: 'CIRCLE_ARCHIVED' });
      for (const actor of [teacherB, guardian, otherManager]) {
        await expect(
          sessionList.execute(actor, circleA.id, '2026-11-01', '2026-11-04'),
        ).rejects.toMatchObject({ code: 'NOT_ALLOWED' });
      }
      await expect(
        sessionList.execute(manager, UNKNOWN_ID, '2026-11-01', '2026-11-04'),
      ).rejects.toMatchObject({ code: 'CIRCLE_NOT_FOUND' });
    });
  });

  describe('ListStudentAttendanceUseCase', () => {
    it("lists the month's records by date to the guardian, teacher and manager", async () => {
      const { open, save, list, teacherA, manager, guardian, circleA, student } = await setup();
      const wed = await open.execute(teacherA, circleA.id);
      const sun = await open.execute(teacherA, circleA.id, '2026-11-01');
      const oct = await open.execute(teacherA, circleA.id, '2026-10-31');
      for (const session of [wed, sun, oct]) {
        await save.execute(teacherA, session.id, [{ studentId: student.id, status: 'PRESENT' }]);
      }
      for (const actor of [guardian, teacherA, manager]) {
        const listed = await list.execute(actor, student.id, '2026-11');
        expect(listed.map((e) => [e.date, e.kind, e.circleId])).toEqual([
          ['2026-11-01', 'EXTRA', circleA.id],
          ['2026-11-04', 'SCHEDULED', circleA.id],
        ]);
      }
    });

    it("shows a former mosque's manager only the records made in that mosque", async () => {
      const {
        list,
        records,
        sessions,
        student,
        students,
        otherMosque,
        otherCircle,
        otherManager,
        mosque,
      } = await setup();
      students.enrollments.set('past', {
        id: '00000000-0000-7000-8000-000000000001',
        studentId: student.id,
        circleId: otherCircle.id,
        mosqueId: otherMosque.id,
        startedAt: new Date('2026-01-01T00:00:00Z'),
        endedAt: new Date('2026-06-01T00:00:00Z'),
      });
      const seed = (id: string, mosqueId: string, circleId: string) => {
        sessions.rows.set(id, {
          id,
          circleId,
          mosqueId,
          date: `2026-11-0${id.slice(-1)}`,
          kind: 'EXTRA',
          openedBy: UNKNOWN_ID,
          openedAt: new Date(),
        });
        records.rows.set(`r${id}`, {
          id: `r${id}`,
          sessionId: id,
          studentId: student.id,
          mosqueId,
          status: 'PRESENT',
          recordedBy: UNKNOWN_ID,
          recordedAt: new Date(),
          updatedAt: new Date(),
          arrivedAt: new Date(),
          clientRecordId: null,
        });
      };
      seed('s1', otherMosque.id, otherCircle.id);
      seed('s2', mosque.id, 'circle');
      const listed = await list.execute(otherManager, student.id, '2026-11');
      expect(listed.map((e) => e.record.id)).toEqual(['rs1']);
    });

    it('forbids outsiders and answers 404 for an unknown student', async () => {
      const { list, student, otherTeacher, teacherB } = await setup();
      for (const actor of [otherTeacher, teacherB]) {
        await expect(list.execute(actor, student.id, '2026-11')).rejects.toMatchObject({
          code: 'NOT_ALLOWED',
        });
      }
      await expect(list.execute(teacherB, UNKNOWN_ID, '2026-11')).rejects.toMatchObject({
        code: 'STUDENT_NOT_FOUND',
      });
    });
  });
});
