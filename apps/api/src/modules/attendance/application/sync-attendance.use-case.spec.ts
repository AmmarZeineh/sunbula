jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import {
  InMemoryAttendance,
  InMemoryRevisions,
  InMemoryRoster,
  InMemorySessions,
  RecordingOutbox,
} from '../../../../test/support/attendance-fakes';
import { studentsTestBed } from '../../../../test/support/students-test-bed';
import type { Actor } from '../../../shared/application/actor';
import type { AttendanceStatus } from '../../../shared/domain/labels.ar';
import { RecordedSessionOpener } from './recorded-session-opener';
import { SaveAttendanceUseCase } from './save-attendance.use-case';
import { type SyncedAttendanceEntry, SyncAttendanceUseCase } from './sync-attendance.use-case';

// The circle and its students start on 2026-09-01; "now" is Wednesday 2026-11-04, 13:00 in
// Damascus (UTC+3).
const FOUNDED = new Date('2026-09-01T09:00:00Z');
const NOW = new Date('2026-11-04T10:00:00Z');
// A Sunday (the circle's schedule day) 17 days before NOW: beyond the 7-day rule of POST.
const OLD_DATE = '2026-10-18';
const OLD_CLASS = new Date('2026-10-18T07:00:00Z');

const id = (n: number) => `019a6000-0000-7000-8000-${String(n).padStart(12, '0')}`;
const minutes = (date: Date, n: number) => new Date(date.getTime() + n * 60_000);

async function setup() {
  const bed = await studentsTestBed();
  bed.clock.set(FOUNDED);
  // A Sunday circle of its own, founded (with its teacher's assignment) before the dates used.
  const { circle, teacher } = await bed.addCircle(bed.mosque.id, 'Sync', '+963944000020');
  const student = await bed.seedStudent(['+963944000100'], teacher, circle.id);
  const classmate = await bed.seedStudent(['+963944000101'], teacher, circle.id);
  bed.clock.set(NOW);

  const sessions = new InMemorySessions();
  const revisions = new InMemoryRevisions();
  const records = new InMemoryAttendance(sessions, revisions);
  const outbox = new RecordingOutbox();
  const roster = new InMemoryRoster(bed.students);
  const sync = new SyncAttendanceUseCase(
    bed.access,
    bed.circles,
    sessions,
    new RecordedSessionOpener(sessions, bed.clock),
    records,
    roster,
    revisions,
    outbox,
    bed.clock,
  );
  const save = new SaveAttendanceUseCase(
    bed.access,
    sessions,
    records,
    roster,
    revisions,
    outbox,
    bed.clock,
  );

  const entry = (
    clientRecordId: string,
    status: AttendanceStatus,
    recordedAt: Date,
    studentId = student.id,
  ): SyncedAttendanceEntry => ({ clientRecordId, studentId, status, recordedAt });

  return {
    ...bed,
    circle,
    teacher,
    student,
    classmate,
    sessions,
    revisions,
    records,
    outbox,
    roster,
    sync,
    save,
    entry,
    run: (actor: Actor, date: string, entries: SyncedAttendanceEntry[]) =>
      sync.execute(actor, { circleId: circle.id, date, records: entries }),
    rowOf(studentId: string) {
      return [...records.rows.values()].find((row) => row.studentId === studentId);
    },
  };
}

describe('SyncAttendanceUseCase', () => {
  it('creates session and records for a past date beyond 7 days', async () => {
    const t = await setup();
    const sheet = await t.run(t.teacher, OLD_DATE, [
      t.entry(id(1), 'ABSENT', OLD_CLASS),
      t.entry(id(2), 'PRESENT', minutes(OLD_CLASS, 1), t.classmate.id),
    ]);

    expect(sheet.date.iso).toBe(OLD_DATE);
    expect(sheet.scheduled).toBe(true);
    expect(sheet.session?.toProps()).toEqual({
      id: expect.any(String),
      circleId: t.circle.id,
      mosqueId: t.mosque.id,
      date: OLD_DATE,
      kind: 'SCHEDULED',
      openedBy: t.teacher.accountId,
      openedAt: NOW,
    });
    expect(sheet.students).toEqual([
      { id: t.student.id, fullName: 'Omar', status: 'ABSENT' },
      { id: t.classmate.id, fullName: 'Omar', status: 'PRESENT' },
    ]);
    expect(t.rowOf(t.student.id)).toEqual({
      id: expect.any(String),
      sessionId: sheet.session?.id,
      studentId: t.student.id,
      mosqueId: t.mosque.id,
      status: 'ABSENT',
      recordedBy: t.teacher.accountId,
      recordedAt: OLD_CLASS,
      updatedAt: NOW,
      clientRecordId: id(1),
    });
    expect(t.outbox.events).toEqual([
      {
        type: 'ABSENCE_RECORDED',
        payload: {
          studentId: t.student.id,
          sessionId: sheet.session?.id,
          circleId: t.circle.id,
          date: OLD_DATE,
        },
      },
    ]);
    // The circle, then (a new session's row is locked by its insert) the students in id order.
    expect(t.circles.lockedIds).toContain(t.circle.id);
    expect(t.roster.lockedStudentIds).toEqual([[t.student.id, t.classmate.id].sort()]);
  });

  it('a second sync of the same date reuses the session (an EXTRA one off the schedule)', async () => {
    const t = await setup();
    const tuesday = new Date('2026-10-20T07:00:00Z');
    const first = await t.run(t.teacher, '2026-10-20', [t.entry(id(1), 'PRESENT', tuesday)]);
    const second = await t.run(t.manager, '2026-10-20', [
      t.entry(id(2), 'LATE', tuesday, t.classmate.id),
    ]);
    expect(first.session?.kind).toBe('EXTRA');
    expect(second.session?.id).toBe(first.session?.id);
    expect(t.sessions.rows.size).toBe(1);
    expect(t.sessions.lockedIds).toEqual([first.session?.id]);
  });

  it('repeat clientRecordId is a no-op even after a manager correction', async () => {
    const t = await setup();
    const synced = await t.run(t.teacher, OLD_DATE, [t.entry(id(1), 'ABSENT', OLD_CLASS)]);
    const sessionId = synced.session?.id ?? '';
    await t.save.execute(t.manager, sessionId, [{ studentId: t.student.id, status: 'PRESENT' }]);

    const retried = await t.run(t.teacher, OLD_DATE, [t.entry(id(1), 'ABSENT', OLD_CLASS)]);

    expect(retried.students[0]).toEqual({ id: t.student.id, fullName: 'Omar', status: 'PRESENT' });
    expect(t.revisions.rows).toHaveLength(1);
    expect(t.outbox.events).toHaveLength(1);
  });

  it('teacher record replaces manager record made earlier', async () => {
    const t = await setup();
    // The manager's entry arrives on the day; the teacher's two weeks later, past any window.
    t.clock.set(minutes(OLD_CLASS, 60));
    await t.run(t.manager, OLD_DATE, [t.entry(id(1), 'PRESENT', minutes(OLD_CLASS, 10))]);
    t.clock.set(NOW);

    const sheet = await t.run(t.teacher, OLD_DATE, [t.entry(id(2), 'ABSENT', OLD_CLASS)]);

    expect(sheet.students[0]?.status).toBe('ABSENT');
    expect(t.rowOf(t.student.id)).toMatchObject({
      status: 'ABSENT',
      recordedBy: t.teacher.accountId,
      recordedAt: OLD_CLASS,
      updatedAt: NOW,
      clientRecordId: id(2),
    });
    expect(t.revisions.rows).toEqual([
      expect.objectContaining({
        entityType: 'ATTENDANCE',
        editedBy: t.teacher.accountId,
        before: {
          status: 'PRESENT',
          recordedBy: t.manager.accountId,
          recordedAt: minutes(OLD_CLASS, 10).toISOString(),
          clientRecordId: id(1),
        },
        after: {
          status: 'ABSENT',
          recordedBy: t.teacher.accountId,
          recordedAt: OLD_CLASS.toISOString(),
          clientRecordId: id(2),
        },
      }),
    ]);
    expect(t.outbox.events.map((event) => event.type)).toEqual(['ABSENCE_RECORDED']);

    // The manager's phone retrying its entry changes nothing.
    await t.run(t.manager, OLD_DATE, [t.entry(id(1), 'PRESENT', minutes(OLD_CLASS, 10))]);
    expect(t.rowOf(t.student.id)?.status).toBe('ABSENT');
  });

  it('a manager entry made before the teacher record arrived does not override it', async () => {
    const t = await setup();
    t.clock.set(minutes(OLD_CLASS, 60));
    await t.run(t.teacher, OLD_DATE, [t.entry(id(1), 'ABSENT', OLD_CLASS)]);
    t.clock.set(NOW);

    const sheet = await t.run(t.manager, OLD_DATE, [
      t.entry(id(2), 'PRESENT', minutes(OLD_CLASS, 30)),
    ]);

    expect(sheet.students[0]?.status).toBe('ABSENT');
    expect(t.rowOf(t.student.id)).toMatchObject({ recordedBy: t.teacher.accountId });
    expect(t.revisions.rows).toHaveLength(0);
  });

  it('manager correction after teacher sync stands and a teacher retry does not undo it', async () => {
    const t = await setup();
    const today = '2026-11-04';
    const lesson = new Date('2026-11-04T06:00:00Z');
    t.clock.set(new Date('2026-11-04T07:00:00Z'));
    await t.run(t.teacher, today, [t.entry(id(1), 'ABSENT', lesson)]);
    t.clock.set(new Date('2026-11-04T08:00:00Z'));
    await t.run(t.manager, today, [t.entry(id(2), 'EXCUSED', new Date('2026-11-04T07:30:00Z'))]);
    expect(t.rowOf(t.student.id)).toMatchObject({ status: 'EXCUSED', clientRecordId: id(2) });

    t.clock.set(new Date('2026-11-04T09:00:00Z'));
    const retried = await t.run(t.teacher, today, [t.entry(id(1), 'ABSENT', lesson)]);

    expect(retried.students[0]?.status).toBe('EXCUSED');
    expect(t.rowOf(t.student.id)).toMatchObject({
      status: 'EXCUSED',
      recordedBy: t.teacher.accountId,
      recordedAt: lesson,
    });
    expect(t.revisions.rows).toHaveLength(1);
    expect(t.outbox.events).toHaveLength(1);
  });

  it('teacher replaced before sync: record made while teacher is accepted', async () => {
    const t = await setup();
    const handover = minutes(OLD_CLASS, 120);
    t.clock.set(handover);
    await t.assignTeacher.execute(t.manager, t.circle.id, {
      teacherPhone: '+963944000030',
      teacherName: 'New teacher',
    });
    t.clock.set(NOW);

    const sheet = await t.run(t.teacher, OLD_DATE, [t.entry(id(1), 'LATE', OLD_CLASS)]);

    expect(sheet.students[0]?.status).toBe('LATE');
    expect(t.rowOf(t.student.id)).toMatchObject({ recordedBy: t.teacher.accountId });
  });

  it('record after teacher was replaced is 403 NOT_ALLOWED', async () => {
    const t = await setup();
    t.clock.set(minutes(OLD_CLASS, -60));
    await t.assignTeacher.execute(t.manager, t.circle.id, {
      teacherPhone: '+963944000030',
      teacherName: 'New teacher',
    });
    t.clock.set(NOW);

    await expect(
      t.run(t.teacher, OLD_DATE, [t.entry(id(1), 'LATE', OLD_CLASS)]),
    ).rejects.toMatchObject({ code: 'NOT_ALLOWED', kind: 'forbidden' });
    expect(t.records.rows.size).toBe(0);
    expect(t.sessions.rows.size).toBe(0);
  });

  it('student moved circle after recordedAt is still accepted', async () => {
    const t = await setup();
    t.clock.set(minutes(OLD_CLASS, 60));
    const moved = await t.students.findById(t.student.id);
    moved?.moveTo({ id: t.circleB.id, mosqueId: t.mosque.id, isActive: true }, t.clock);
    if (moved) await t.students.save(moved);
    const deactivated = await t.students.findById(t.classmate.id);
    deactivated?.deactivate(t.clock);
    if (deactivated) await t.students.save(deactivated);
    t.clock.set(NOW);

    await t.run(t.teacher, OLD_DATE, [
      t.entry(id(1), 'PRESENT', OLD_CLASS),
      t.entry(id(2), 'ABSENT', OLD_CLASS, t.classmate.id),
    ]);

    expect(t.rowOf(t.student.id)?.status).toBe('PRESENT');
    expect(t.rowOf(t.classmate.id)?.status).toBe('ABSENT');
  });

  it('a student not in the circle at recordedAt is 400 STUDENT_NOT_IN_CIRCLE', async () => {
    const t = await setup();
    const outsider = await t.seedStudent(['+963944000102']); // joined circle A at NOW
    await expect(
      t.run(t.teacher, OLD_DATE, [t.entry(id(1), 'PRESENT', OLD_CLASS, outsider.id)]),
    ).rejects.toMatchObject({ code: 'STUDENT_NOT_IN_CIRCLE' });
  });

  it('refuses writes at arrival in an archived circle or a deactivated mosque', async () => {
    const t = await setup();
    t.clock.set(minutes(OLD_CLASS, 60));
    for (const studentId of [t.student.id, t.classmate.id]) {
      const leaving = await t.students.findById(studentId);
      leaving?.deactivate(t.clock);
      if (leaving) await t.students.save(leaving);
    }
    const stored = await t.circles.findById(t.circle.id);
    if (stored) await t.archive(stored);
    t.clock.set(NOW);
    await expect(
      t.run(t.teacher, OLD_DATE, [t.entry(id(1), 'PRESENT', OLD_CLASS)]),
    ).rejects.toMatchObject({ code: 'CIRCLE_ARCHIVED', kind: 'conflict' });

    const t2 = await setup();
    await t2.deactivateMosque();
    await expect(
      t2.run(t2.teacher, OLD_DATE, [t2.entry(id(1), 'PRESENT', OLD_CLASS)]),
    ).rejects.toMatchObject({ code: 'MOSQUE_DEACTIVATED', kind: 'conflict' });
  });

  it('refuses outsiders: another teacher, another mosque, a guardian', async () => {
    const t = await setup();
    const guardian: Actor = { accountId: await t.accountIdOf('+963944000100') };
    for (const actor of [t.teacherA, t.otherManager, guardian]) {
      await expect(
        t.run(actor, OLD_DATE, [t.entry(id(1), 'PRESENT', OLD_CLASS)]),
      ).rejects.toMatchObject({ code: 'NOT_ALLOWED' });
    }
  });

  it('a clientRecordId already used for another student is 409 IDEMPOTENCY_KEY_REUSED', async () => {
    const t = await setup();
    await t.run(t.teacher, OLD_DATE, [t.entry(id(1), 'PRESENT', OLD_CLASS)]);
    await expect(
      t.run(t.teacher, OLD_DATE, [t.entry(id(1), 'PRESENT', OLD_CLASS, t.classmate.id)]),
    ).rejects.toMatchObject({ code: 'IDEMPOTENCY_KEY_REUSED', kind: 'conflict' });
  });

  it('recordedAt more than 5 minutes ahead is 400 RECORDED_AT_IN_FUTURE', async () => {
    const t = await setup();
    const today = '2026-11-04';
    await expect(
      t.run(t.teacher, today, [t.entry(id(1), 'PRESENT', new Date(NOW.getTime() + 300_001))]),
    ).rejects.toMatchObject({ code: 'RECORDED_AT_IN_FUTURE', kind: 'validation' });
    expect(t.records.rows.size).toBe(0);
    // Exactly 5 minutes of skew is still accepted.
    await expect(
      t.run(t.teacher, today, [t.entry(id(1), 'PRESENT', minutes(NOW, 5))]),
    ).resolves.toBeDefined();
  });

  it('recordedAt on another Damascus date is 400 RECORDED_AT_NOT_ON_DATE', async () => {
    const t = await setup();
    // 21:30 UTC on Nov 3 is already 00:30 on Nov 4 in Damascus.
    await expect(
      t.run(t.teacher, '2026-11-03', [t.entry(id(1), 'PRESENT', new Date('2026-11-03T21:30:00Z'))]),
    ).rejects.toMatchObject({ code: 'RECORDED_AT_NOT_ON_DATE', kind: 'validation' });
    await expect(
      t.run(t.teacher, '2026-11-03', [t.entry(id(1), 'PRESENT', new Date('2026-11-03T20:59:00Z'))]),
    ).resolves.toBeDefined();
  });

  it('future date is 400 SESSION_DATE_IN_FUTURE', async () => {
    const t = await setup();
    await expect(
      t.run(t.teacher, '2026-11-05', [t.entry(id(1), 'PRESENT', NOW)]),
    ).rejects.toMatchObject({ code: 'SESSION_DATE_IN_FUTURE', kind: 'validation' });
    expect(t.sessions.rows.size).toBe(0);
  });
});
