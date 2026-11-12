import type {
  AttendanceRecordRepository,
  StudentAttendance,
} from '../../src/modules/attendance/application/attendance-record.repository.port';
import type {
  AttendanceRoster,
  DatedRosterStudent,
  RosterStudent,
} from '../../src/modules/attendance/application/attendance-roster.port';
import type { SessionRepository } from '../../src/modules/attendance/application/session.repository.port';
import {
  AttendanceRecord,
  type AttendanceRecordProps,
} from '../../src/modules/attendance/domain/attendance-record';
import {
  type CircleEnrollment,
  enrollmentCovers,
} from '../../src/modules/attendance/domain/circle-enrollment';
import { Session, type SessionProps } from '../../src/modules/attendance/domain/session';
import type {
  NotificationOutbox,
  OutboxEvent,
} from '../../src/shared/application/notification-outbox.port';
import type { RevisionRepository } from '../../src/shared/application/revision.repository.port';
import type { LocalDate } from '../../src/shared/domain/local-date';
import type { Revision } from '../../src/shared/domain/revision';
import type { InMemoryStudents } from './student-fakes';

const byId = <T extends { id: string }>(a: T, b: T) => a.id.localeCompare(b.id);

/** In-memory SessionRepository with the unique index on (circleId, date). */
export class InMemorySessions implements SessionRepository {
  readonly rows = new Map<string, SessionProps>();
  /** Records lock requests so tests can check that attendance saves lock the session. */
  readonly lockedIds: string[] = [];
  /** Every row lock taken, as `session:<id>` (see InMemoryCircles.lockLog). */
  lockLog: string[] = [];

  async findById(id: string): Promise<Session | null> {
    const row = this.rows.get(id);
    return row ? Session.restore(row) : null;
  }
  findByIdForUpdate(id: string): Promise<Session | null> {
    this.lockedIds.push(id);
    this.lockLog.push(`session:${id}`);
    return this.findById(id);
  }
  async findByCircleAndDate(circleId: string, date: string): Promise<Session | null> {
    const row = [...this.rows.values()].find((s) => s.circleId === circleId && s.date === date);
    return row ? Session.restore(row) : null;
  }
  async listByCircleBetween(circleId: string, from: string, to: string): Promise<Session[]> {
    return [...this.rows.values()]
      .filter((s) => s.circleId === circleId && s.date >= from && s.date <= to)
      .sort((a, b) => a.date.localeCompare(b.date))
      .map((row) => Session.restore(row));
  }
  async save(session: Session): Promise<void> {
    const row = session.toProps();
    if (await this.findByCircleAndDate(row.circleId, row.date)) {
      throw new Error('unique violation: Session_circleId_date_key');
    }
    this.rows.set(row.id, row);
  }
}

/**
 * In-memory AttendanceRecordRepository with the unique indexes on (sessionId, studentId) and
 * clientRecordId; reads earlier client ids from the revisions store, as the Prisma one does.
 */
export class InMemoryAttendance implements AttendanceRecordRepository {
  readonly rows = new Map<string, AttendanceRecordProps>();

  constructor(
    private readonly sessions: InMemorySessions,
    private readonly revisions: InMemoryRevisions = new InMemoryRevisions(),
  ) {}

  async listByClientRecordIds(clientRecordIds: readonly string[]): Promise<AttendanceRecord[]> {
    return [...this.rows.values()]
      .filter((r) => r.clientRecordId !== null && clientRecordIds.includes(r.clientRecordId))
      .map((r) => AttendanceRecord.restore(r));
  }
  async appliedClientRecordIds(recordIds: readonly string[]): Promise<Map<string, Set<string>>> {
    const applied = new Map<string, Set<string>>();
    const add = (recordId: string, value: unknown) => {
      if (typeof value !== 'string') return;
      applied.set(recordId, (applied.get(recordId) ?? new Set()).add(value));
    };
    for (const recordId of recordIds) add(recordId, this.rows.get(recordId)?.clientRecordId);
    for (const revision of this.revisions.rows) {
      if (revision.entityType !== 'ATTENDANCE' || !recordIds.includes(revision.entityId)) continue;
      add(revision.entityId, revision.before['clientRecordId']);
      add(revision.entityId, revision.after['clientRecordId']);
    }
    return applied;
  }

  async listBySession(sessionId: string): Promise<AttendanceRecord[]> {
    return [...this.rows.values()]
      .filter((r) => r.sessionId === sessionId)
      .sort(byId)
      .map((r) => AttendanceRecord.restore(r));
  }
  async listByStudentInMonth(studentId: string, month: string): Promise<StudentAttendance[]> {
    const entries: StudentAttendance[] = [];
    for (const row of [...this.rows.values()].sort(byId)) {
      const session = this.sessions.rows.get(row.sessionId);
      if (row.studentId !== studentId || !session?.date.startsWith(`${month}-`)) continue;
      entries.push({
        record: AttendanceRecord.restore(row),
        circleId: session.circleId,
        date: session.date,
        kind: session.kind,
      });
    }
    return entries.sort((a, b) => a.date.localeCompare(b.date));
  }
  async save(record: AttendanceRecord): Promise<void> {
    const row = record.toProps();
    const clash = [...this.rows.values()].find(
      (r) => r.id !== row.id && r.sessionId === row.sessionId && r.studentId === row.studentId,
    );
    if (clash) throw new Error('unique violation: AttendanceRecord_sessionId_studentId_key');
    const sameClientId = [...this.rows.values()].find(
      (r) =>
        r.id !== row.id && row.clientRecordId !== null && r.clientRecordId === row.clientRecordId,
    );
    if (sameClientId) throw new Error('unique violation: AttendanceRecord_clientRecordId_key');
    this.rows.set(row.id, row);
  }
}

export class InMemoryRevisions implements RevisionRepository {
  readonly rows: Revision[] = [];
  async add(revision: Revision): Promise<void> {
    this.rows.push(revision);
  }
}

export class RecordingOutbox implements NotificationOutbox {
  readonly events: OutboxEvent[] = [];
  async enqueue(event: OutboxEvent): Promise<void> {
    this.events.push(event);
  }
}

/** AttendanceRoster over the students fake (its rows and enrollments). */
export class InMemoryRoster implements AttendanceRoster {
  /** Each lockStudents call's ids, so tests can check the lock order. */
  readonly lockedStudentIds: string[][] = [];
  /** Every row lock taken, as `student:<id>` (see InMemoryCircles.lockLog). */
  lockLog: string[] = [];

  constructor(private readonly students: InMemoryStudents) {}

  async lockStudents(studentIds: readonly string[]): Promise<void> {
    this.lockedStudentIds.push([...studentIds]);
    this.lockLog.push(...studentIds.map((id) => `student:${id}`));
  }

  async currentStudents(circleId: string): Promise<RosterStudent[]> {
    return [...this.students.rows.values()]
      .filter((s) => s.currentCircleId === circleId && s.status === 'ACTIVE')
      .sort(byId)
      .map((s) => ({ id: s.id, fullName: s.fullName }));
  }
  async studentsEnrolledOn(circleId: string, date: LocalDate): Promise<DatedRosterStudent[]> {
    const ids = [...this.students.rows.keys()];
    const covering = (await this.enrollmentsInCircle(circleId, ids)).filter((e) =>
      enrollmentCovers(e, date),
    );
    return [...this.students.rows.values()]
      .filter((s) => covering.some((e) => e.studentId === s.id))
      .sort(byId)
      .map((s) => ({
        id: s.id,
        fullName: s.fullName,
        status: s.status,
        currentMosqueId: s.currentMosqueId,
      }));
  }
  async enrollmentsInCircle(
    circleId: string,
    studentIds: readonly string[],
  ): Promise<CircleEnrollment[]> {
    return [...this.students.enrollments.values()]
      .filter((e) => e.circleId === circleId && studentIds.includes(e.studentId))
      .map((e) => ({
        studentId: e.studentId,
        studentStatus: this.students.rows.get(e.studentId)?.status ?? 'INACTIVE',
        studentCurrentMosqueId: this.students.rows.get(e.studentId)?.currentMosqueId ?? null,
        startedAt: e.startedAt,
        endedAt: e.endedAt,
      }));
  }
}
