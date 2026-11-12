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
  // One journal of row locks across circles, sessions and students.
  sessions.lockLog = bed.lockLog;
  roster.lockLog = bed.lockLog;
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
    /** The outcome of each record, in request order. */
    outcomes: (results: { outcome: string; code?: string }[]) =>
      results.map((result) => (result.code ? `${result.outcome}:${result.code}` : result.outcome)),
    rowOf(studentId: string) {
      return [...records.rows.values()].find((row) => row.studentId === studentId);
    },
  };
}

describe('SyncAttendanceUseCase', () => {
  it('creates session and records for a past date beyond 7 days', async () => {
    const t = await setup();
    t.lockLog.length = 0;
    const { sheet, results } = await t.run(t.teacher, OLD_DATE, [
      t.entry(id(1), 'ABSENT', OLD_CLASS),
      t.entry(id(2), 'PRESENT', minutes(OLD_CLASS, 1), t.classmate.id),
    ]);

    expect(results).toEqual([
      { clientRecordId: id(1), outcome: 'applied' },
      { clientRecordId: id(2), outcome: 'applied' },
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
      arrivedAt: NOW,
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
    expect(t.lockLog).toEqual([
      `circle:${t.circle.id}`,
      ...[t.student.id, t.classmate.id].sort().map((s) => `student:${s}`),
    ]);
  });

  it('a second sync of the same date reuses the session (an EXTRA one off the schedule)', async () => {
    const t = await setup();
    const tuesday = new Date('2026-10-20T07:00:00Z');
    const first = await t.run(t.teacher, '2026-10-20', [t.entry(id(1), 'PRESENT', tuesday)]);
    t.lockLog.length = 0;
    const second = await t.run(t.manager, '2026-10-20', [
      t.entry(id(2), 'LATE', tuesday, t.classmate.id),
    ]);
    expect(first.sheet.session?.kind).toBe('EXTRA');
    expect(second.sheet.session?.id).toBe(first.sheet.session?.id);
    expect(t.sessions.rows.size).toBe(1);
    expect(t.lockLog).toEqual([
      `circle:${t.circle.id}`,
      `session:${first.sheet.session?.id}`,
      `student:${t.classmate.id}`,
    ]);
  });

  it("loads the circle's teacher history once per batch", async () => {
    const t = await setup();
    const history = jest.spyOn(t.teacherAssignments, 'historyOf');
    await t.run(t.teacher, OLD_DATE, [
      t.entry(id(1), 'PRESENT', OLD_CLASS),
      t.entry(id(2), 'PRESENT', minutes(OLD_CLASS, 1), t.classmate.id),
    ]);
    expect(history).toHaveBeenCalledTimes(1);
  });

  it('repeat clientRecordId is a no-op even after a manager correction', async () => {
    const t = await setup();
    const synced = await t.run(t.teacher, OLD_DATE, [t.entry(id(1), 'ABSENT', OLD_CLASS)]);
    const sessionId = synced.sheet.session?.id ?? '';
    await t.save.execute(t.manager, sessionId, [{ studentId: t.student.id, status: 'PRESENT' }]);

    const retried = await t.run(t.teacher, OLD_DATE, [t.entry(id(1), 'ABSENT', OLD_CLASS)]);

    expect(t.outcomes(retried.results)).toEqual(['unchanged']);
    expect(retried.sheet.students[0]).toEqual({
      id: t.student.id,
      fullName: 'Omar',
      status: 'PRESENT',
    });
    expect(t.revisions.rows).toHaveLength(1);
    expect(t.outbox.events).toHaveLength(1);
  });

  it('teacher record replaces manager record made earlier', async () => {
    const t = await setup();
    // The manager's entry arrives on the day; the teacher's two weeks later, past any window.
    t.clock.set(minutes(OLD_CLASS, 60));
    await t.run(t.manager, OLD_DATE, [t.entry(id(1), 'PRESENT', minutes(OLD_CLASS, 10))]);
    t.clock.set(NOW);

    const { sheet, results } = await t.run(t.teacher, OLD_DATE, [
      t.entry(id(2), 'ABSENT', OLD_CLASS),
    ]);

    expect(t.outcomes(results)).toEqual(['applied']);
    expect(sheet.students[0]?.status).toBe('ABSENT');
    expect(t.rowOf(t.student.id)).toMatchObject({
      status: 'ABSENT',
      recordedBy: t.teacher.accountId,
      recordedAt: OLD_CLASS,
      updatedAt: NOW,
      arrivedAt: NOW,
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
    const retried = await t.run(t.manager, OLD_DATE, [
      t.entry(id(1), 'PRESENT', minutes(OLD_CLASS, 10)),
    ]);
    expect(t.outcomes(retried.results)).toEqual(['unchanged']);
    expect(t.rowOf(t.student.id)?.status).toBe('ABSENT');
  });

  it('a manager entry made before the teacher record arrived does not override it', async () => {
    const t = await setup();
    t.clock.set(minutes(OLD_CLASS, 60));
    await t.run(t.teacher, OLD_DATE, [t.entry(id(1), 'ABSENT', OLD_CLASS)]);
    t.clock.set(NOW);

    const { sheet, results } = await t.run(t.manager, OLD_DATE, [
      t.entry(id(2), 'PRESENT', minutes(OLD_CLASS, 30)),
    ]);

    expect(t.outcomes(results)).toEqual(['unchanged']);
    expect(sheet.students[0]?.status).toBe('ABSENT');
    expect(t.rowOf(t.student.id)).toMatchObject({ recordedBy: t.teacher.accountId });
    expect(t.revisions.rows).toHaveLength(0);
  });

  it("a manager entry made after the teacher record arrived stands, even after the teacher's later edit", async () => {
    const t = await setup();
    const today = '2026-11-04';
    // The teacher's record arrives at 07:00; the manager records offline at 07:30; the teacher
    // corrects at 08:00 (arriving 08:10); the manager's phone syncs at 09:00.
    t.clock.set(new Date('2026-11-04T07:00:00Z'));
    await t.run(t.teacher, today, [t.entry(id(1), 'ABSENT', new Date('2026-11-04T06:00:00Z'))]);
    t.clock.set(new Date('2026-11-04T08:10:00Z'));
    const corrected = await t.run(t.teacher, today, [
      t.entry(id(2), 'LATE', new Date('2026-11-04T08:00:00Z')),
    ]);
    expect(t.outcomes(corrected.results)).toEqual(['applied']);
    t.clock.set(new Date('2026-11-04T09:00:00Z'));

    const { results } = await t.run(t.manager, today, [
      t.entry(id(3), 'EXCUSED', new Date('2026-11-04T07:30:00Z')),
    ]);

    expect(t.outcomes(results)).toEqual(['applied']);
    expect(t.rowOf(t.student.id)).toMatchObject({
      status: 'EXCUSED',
      recordedBy: t.teacher.accountId,
      arrivedAt: new Date('2026-11-04T07:00:00Z'),
    });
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

    expect(t.outcomes(retried.results)).toEqual(['unchanged']);
    expect(retried.sheet.students[0]?.status).toBe('EXCUSED');
    expect(t.rowOf(t.student.id)).toMatchObject({
      status: 'EXCUSED',
      recordedBy: t.teacher.accountId,
      recordedAt: lesson,
    });
    expect(t.revisions.rows).toHaveLength(1);
    expect(t.outbox.events).toHaveLength(1);
  });

  it("the 24 hours of a teacher's own correction run to the correction's recordedAt, not its arrival", async () => {
    const t = await setup();
    t.clock.set(minutes(OLD_CLASS, 60));
    await t.run(t.teacher, OLD_DATE, [t.entry(id(1), 'PRESENT', OLD_CLASS)]);
    t.clock.set(NOW); // 17 days later

    const within = await t.run(t.teacher, OLD_DATE, [
      t.entry(id(2), 'LATE', minutes(OLD_CLASS, 120)),
    ]);
    const after = await t.run(t.teacher, OLD_DATE, [
      t.entry(id(3), 'ABSENT', minutes(OLD_CLASS, 30 * 60)),
    ]);

    expect(t.outcomes(within.results)).toEqual(['applied']);
    expect(t.outcomes(after.results)).toEqual(['rejected:EDIT_WINDOW_CLOSED']);
    expect(t.rowOf(t.student.id)?.status).toBe('LATE');
  });

  it('teacher replaced before sync: record made while teacher is accepted', async () => {
    const t = await setup();
    t.clock.set(minutes(OLD_CLASS, 120));
    await t.assignTeacher.execute(t.manager, t.circle.id, {
      teacherPhone: '+963944000030',
      teacherName: 'New teacher',
    });
    t.clock.set(NOW);

    const { sheet, results } = await t.run(t.teacher, OLD_DATE, [
      t.entry(id(1), 'LATE', OLD_CLASS),
    ]);

    expect(t.outcomes(results)).toEqual(['applied']);
    expect(sheet.students[0]?.status).toBe('LATE');
    expect(t.rowOf(t.student.id)).toMatchObject({ recordedBy: t.teacher.accountId });
  });

  it('record after teacher was replaced is rejected NOT_ALLOWED', async () => {
    const t = await setup();
    t.clock.set(minutes(OLD_CLASS, -60));
    await t.assignTeacher.execute(t.manager, t.circle.id, {
      teacherPhone: '+963944000030',
      teacherName: 'New teacher',
    });
    t.clock.set(NOW);

    const { sheet, results } = await t.run(t.teacher, OLD_DATE, [
      t.entry(id(1), 'LATE', OLD_CLASS),
    ]);

    expect(t.outcomes(results)).toEqual(['rejected:NOT_ALLOWED']);
    expect(sheet.session).toBeNull();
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

    const { results } = await t.run(t.teacher, OLD_DATE, [
      t.entry(id(1), 'PRESENT', OLD_CLASS),
      t.entry(id(2), 'ABSENT', OLD_CLASS, t.classmate.id),
    ]);

    expect(t.outcomes(results)).toEqual(['applied', 'applied']);
    expect(t.rowOf(t.student.id)?.status).toBe('PRESENT');
    expect(t.rowOf(t.classmate.id)?.status).toBe('ABSENT');
  });

  it('a mixed batch applies every valid record and rejects only the others', async () => {
    const t = await setup();
    const outsider = await t.seedStudent(['+963944000102']); // joined circle A at NOW
    await t.run(t.teacher, OLD_DATE, [t.entry(id(9), 'PRESENT', OLD_CLASS, t.classmate.id)]);
    const third = await t.seedStudent(['+963944000103'], t.teacher, t.circle.id);

    const { sheet, results } = await t.run(t.teacher, OLD_DATE, [
      t.entry(id(1), 'ABSENT', OLD_CLASS),
      t.entry(id(2), 'PRESENT', OLD_CLASS, outsider.id),
      t.entry(id(9), 'LATE', OLD_CLASS, third.id),
      t.entry(id(3), 'LATE', minutes(NOW, 6), t.classmate.id),
    ]);

    expect(results).toEqual([
      { clientRecordId: id(1), outcome: 'applied' },
      { clientRecordId: id(2), outcome: 'rejected', code: 'STUDENT_NOT_IN_CIRCLE' },
      { clientRecordId: id(9), outcome: 'rejected', code: 'IDEMPOTENCY_KEY_REUSED' },
      { clientRecordId: id(3), outcome: 'rejected', code: 'RECORDED_AT_IN_FUTURE' },
    ]);
    expect(sheet.students.find((s) => s.id === t.student.id)?.status).toBe('ABSENT');
    expect(t.rowOf(t.classmate.id)?.status).toBe('PRESENT');
    expect(t.outbox.events).toHaveLength(1);
  });

  it('refuses a fresh batch at arrival in an archived circle or a deactivated mosque', async () => {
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

  it('a retry still replays after the circle was archived or the mosque deactivated', async () => {
    const t = await setup();
    await t.run(t.teacher, OLD_DATE, [t.entry(id(1), 'ABSENT', OLD_CLASS)]);
    for (const studentId of [t.student.id, t.classmate.id]) {
      const leaving = await t.students.findById(studentId);
      leaving?.deactivate(t.clock);
      if (leaving) await t.students.save(leaving);
    }
    const stored = await t.circles.findById(t.circle.id);
    if (stored) await t.archive(stored);
    await t.deactivateMosque();

    const { results } = await t.run(t.teacher, OLD_DATE, [
      t.entry(id(1), 'ABSENT', OLD_CLASS),
      t.entry(id(2), 'PRESENT', OLD_CLASS, t.classmate.id),
    ]);

    expect(t.outcomes(results)).toEqual(['unchanged', 'rejected:CIRCLE_ARCHIVED']);
    expect(t.records.rows.size).toBe(1);
    expect(t.outbox.events).toHaveLength(1);
  });

  it('refuses outsiders as a whole: another teacher, another mosque, a guardian', async () => {
    const t = await setup();
    const guardian: Actor = { accountId: await t.accountIdOf('+963944000100') };
    for (const actor of [t.teacherA, t.otherManager, guardian]) {
      await expect(
        t.run(actor, OLD_DATE, [t.entry(id(1), 'PRESENT', OLD_CLASS)]),
      ).rejects.toMatchObject({ code: 'NOT_ALLOWED' });
    }
  });

  it('recordedAt more than 5 minutes ahead is rejected RECORDED_AT_IN_FUTURE', async () => {
    const t = await setup();
    const today = '2026-11-04';
    const ahead = await t.run(t.teacher, today, [
      t.entry(id(1), 'PRESENT', new Date(NOW.getTime() + 300_001)),
    ]);
    expect(t.outcomes(ahead.results)).toEqual(['rejected:RECORDED_AT_IN_FUTURE']);
    expect(t.records.rows.size).toBe(0);
    // Exactly 5 minutes of skew is still accepted.
    const skewed = await t.run(t.teacher, today, [t.entry(id(1), 'PRESENT', minutes(NOW, 5))]);
    expect(t.outcomes(skewed.results)).toEqual(['applied']);
  });

  it('recordedAt before the Damascus date is rejected RECORDED_AT_BEFORE_DATE; later days are fine', async () => {
    const t = await setup();
    // 20:59 UTC on Nov 2 is still Nov 2 in Damascus; 21:00 UTC is midnight starting Nov 3.
    const early = await t.run(t.teacher, '2026-11-03', [
      t.entry(id(1), 'PRESENT', new Date('2026-11-02T20:59:00Z')),
    ]);
    expect(t.outcomes(early.results)).toEqual(['rejected:RECORDED_AT_BEFORE_DATE']);
    const nextDay = await t.run(t.teacher, '2026-11-03', [
      t.entry(id(1), 'PRESENT', new Date('2026-11-04T06:00:00Z')),
    ]);
    expect(t.outcomes(nextDay.results)).toEqual(['applied']);
  });

  it('future date is 400 SESSION_DATE_IN_FUTURE', async () => {
    const t = await setup();
    await expect(
      t.run(t.teacher, '2026-11-05', [t.entry(id(1), 'PRESENT', NOW)]),
    ).rejects.toMatchObject({ code: 'SESSION_DATE_IN_FUTURE', kind: 'validation' });
    expect(t.sessions.rows.size).toBe(0);
  });
});
