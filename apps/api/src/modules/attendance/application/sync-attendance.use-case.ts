import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import {
  NOTIFICATION_OUTBOX,
  type NotificationOutbox,
} from '../../../shared/application/notification-outbox.port';
import {
  REVISION_REPOSITORY,
  type RevisionRepository,
} from '../../../shared/application/revision.repository.port';
import { circleNotFound } from '../../../shared/domain/circle-errors';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { DomainError } from '../../../shared/domain/domain-error';
import { EditWindow } from '../../../shared/domain/edit-window';
import type { AttendanceStatus } from '../../../shared/domain/labels.ar';
import { LocalDate } from '../../../shared/domain/local-date';
import { assertRecordedAt, assertSessionDateNotInFuture } from '../../../shared/domain/record-time';
import { recordRevision } from '../../../shared/domain/revision';
import {
  CIRCLE_REPOSITORY,
  type CircleRepository,
} from '../../circles/application/circle.repository.port';
import { type AttendanceChange, AttendanceRecord } from '../domain/attendance-record';
import { enrollmentCoversAt } from '../domain/circle-enrollment';
import { clientRecordIdReused, studentNotInCircle } from '../domain/errors';
import type { Session, SessionCircle } from '../domain/session';
import {
  ATTENDANCE_RECORD_REPOSITORY,
  type AttendanceRecordRepository,
} from './attendance-record.repository.port';
import { ATTENDANCE_ROSTER, type AttendanceRoster } from './attendance-roster.port';
import { RecordedSessionOpener } from './recorded-session-opener';
import { type SessionSheet, sessionSheetOn } from './session-sheet';
import { SESSION_REPOSITORY, type SessionRepository } from './session.repository.port';

/** One attendance record as the phone queued it. */
export interface SyncedAttendanceEntry {
  /** Generated on the phone, kept across retries: a repeat is the same write. */
  clientRecordId: string;
  studentId: string;
  status: AttendanceStatus;
  /** When it was recorded in class (the phone's clock). */
  recordedAt: Date;
}

export interface SyncAttendanceCommand {
  circleId: string;
  /** The session's local date, YYYY-MM-DD (Asia/Damascus). */
  date: string;
  records: readonly SyncedAttendanceEntry[];
}

/** What applying one entry does, decided before anything is written. */
type Step =
  | { kind: 'create'; record: AttendanceRecord }
  | { kind: 'change'; record: AttendanceRecord; change: AttendanceChange; wasAbsent: boolean }
  | { kind: 'unchanged' };

/**
 * Attendance recorded in class and sent later, possibly days later from an offline phone,
 * addressed by circle and date: the date's session is opened if missing (any date up to today).
 * Every record is judged at its recordedAt (400 RECORDED_AT_IN_FUTURE, 400
 * RECORDED_AT_NOT_ON_DATE): the actor must have taught the circle then or manage its mosque now
 * (403 NOT_ALLOWED), and the student must have been in the circle then (400
 * STUDENT_NOT_IN_CIRCLE; a move or deactivation since does not matter). At arrival the circle
 * must be active and the mosque not deactivated (409).
 *
 * Each record, in order:
 * 1. its clientRecordId was already applied to the student's record: nothing happens (a retry,
 *    even after a later correction, never re-applies an old write); applied to another record:
 *    409 IDEMPOTENCY_KEY_REUSED;
 * 2. no record yet: it is created;
 * 3. the actor was the circle's teacher at recordedAt and the record is another account's: the
 *    teacher's record replaces it (Revision, no EditWindow);
 * 4. the actor was not the teacher then, the record is the circle's teacher's, and this entry
 *    was made before the record last changed on the server (before the teacher's record
 *    arrived, or before a later correction): the teacher's record stands, nothing happens;
 * 5. otherwise a correction under EditWindow (measured from the record's recordedAt); the same
 *    status changes nothing.
 * ABSENCE_RECORDED is enqueued whenever a student becomes ABSENT, as PUT
 * /sessions/:id/attendance does. All or nothing, under the locks Circle → Session → Students
 * (by id). Returns the date's sheet as GET /circles/:id/sessions/:date shows it.
 */
@Injectable()
export class SyncAttendanceUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
    @Inject(SESSION_REPOSITORY) private readonly sessions: SessionRepository,
    private readonly opener: RecordedSessionOpener,
    @Inject(ATTENDANCE_RECORD_REPOSITORY) private readonly records: AttendanceRecordRepository,
    @Inject(ATTENDANCE_ROSTER) private readonly roster: AttendanceRoster,
    @Inject(REVISION_REPOSITORY) private readonly revisions: RevisionRepository,
    @Inject(NOTIFICATION_OUTBOX) private readonly outbox: NotificationOutbox,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(actor: Actor, command: SyncAttendanceCommand): Promise<SessionSheet> {
    const date = LocalDate.parse(command.date);
    assertSessionDateNotInFuture(date, this.clock);
    for (const entry of command.records) assertRecordedAt(entry.recordedAt, this.clock, date);
    assertDistinct(command.records);

    // Lock first, so the checks below see the state the previous writer committed.
    const circle = await this.circles.findByIdForUpdate(command.circleId);
    if (!circle) throw circleNotFound();
    const asTeacher = await this.access.assertCanRecordAt(
      actor,
      circle.id,
      command.records.map((entry) => entry.recordedAt),
    );
    await this.access.assertMosqueWritable(circle.mosqueId);
    const session = await this.opener.findOrOpen(circle, date, actor.accountId);
    const studentIds = [...new Set(command.records.map((entry) => entry.studentId))].sort();
    await this.roster.lockStudents(studentIds);

    const steps = await this.plan(actor, circle, session, command.records, asTeacher);
    for (const step of steps) await this.apply(actor, session, step);
    const { sessions, records, roster } = this;
    return sessionSheetOn({ sessions, records, roster }, circle, date);
  }

  private async plan(
    actor: Actor,
    circle: SessionCircle,
    session: Session,
    entries: readonly SyncedAttendanceEntry[],
    asTeacher: readonly boolean[],
  ): Promise<Step[]> {
    const existing = new Map(
      (await this.records.listBySession(session.id)).map((record) => [record.studentId, record]),
    );
    const applied = await this.records.appliedClientRecordIds(
      [...existing.values()].map((record) => record.id),
    );
    const elsewhere = new Set(
      (await this.records.listByClientRecordIds(entries.map((entry) => entry.clientRecordId)))
        .map((record) => record.clientRecordId)
        .filter((id): id is string => id !== null),
    );
    const enrollments = await this.roster.enrollmentsInCircle(
      circle.id,
      entries.map((entry) => entry.studentId),
    );
    const isManager = await this.access.isManagerOf(actor, circle.mosqueId);

    const steps: Step[] = [];
    for (const [index, entry] of entries.entries()) {
      const record = existing.get(entry.studentId);
      if (record && applied.get(record.id)?.has(entry.clientRecordId)) {
        steps.push({ kind: 'unchanged' });
        continue;
      }
      if (elsewhere.has(entry.clientRecordId)) throw clientRecordIdReused();
      const wasInCircle = enrollments.some(
        (enrollment) =>
          enrollment.studentId === entry.studentId &&
          enrollmentCoversAt(enrollment, entry.recordedAt),
      );
      if (!wasInCircle) throw studentNotInCircle();
      steps.push(
        record
          ? await this.planChange(
              actor,
              circle,
              record,
              entry,
              asTeacher[index] === true,
              isManager,
            )
          : { kind: 'create', record: this.created(actor, session, entry) },
      );
    }
    return steps;
  }

  private created(actor: Actor, session: Session, entry: SyncedAttendanceEntry): AttendanceRecord {
    return AttendanceRecord.record(
      {
        sessionId: session.id,
        studentId: entry.studentId,
        mosqueId: session.mosqueId,
        status: entry.status,
        recordedBy: actor.accountId,
        recordedAt: entry.recordedAt,
        clientRecordId: entry.clientRecordId,
      },
      this.clock,
    );
  }

  /** Rules 3 to 5 for a student who already has a record in the session. */
  private async planChange(
    actor: Actor,
    circle: SessionCircle,
    record: AttendanceRecord,
    entry: SyncedAttendanceEntry,
    actorTaught: boolean,
    isManager: boolean,
  ): Promise<Step> {
    const wasAbsent = record.isAbsent;
    if (actorTaught && record.recordedBy !== actor.accountId) {
      const change = record.replaceBy({ ...entry, recordedBy: actor.accountId }, this.clock);
      return { kind: 'change', record, change, wasAbsent };
    }
    if (
      !actorTaught &&
      entry.recordedAt.getTime() < record.updatedAt.getTime() &&
      (await this.access.wasTeacherOf(record.recordedBy, circle.id, record.recordedAt))
    ) {
      return { kind: 'unchanged' };
    }
    if (record.status === entry.status) return { kind: 'unchanged' };
    EditWindow.assertCanEdit(actor, record.editable, isManager, this.clock);
    const change = record.correctOffline(entry.status, entry.clientRecordId, this.clock);
    return { kind: 'change', record, change, wasAbsent };
  }

  private async apply(actor: Actor, session: Session, step: Step): Promise<void> {
    if (step.kind === 'unchanged') return;
    await this.records.save(step.record);
    if (step.kind === 'change') {
      await this.revisions.add(
        recordRevision(
          {
            entityType: 'ATTENDANCE',
            entityId: step.record.id,
            editedBy: actor.accountId,
            ...step.change,
          },
          this.clock,
        ),
      );
    }
    const becameAbsent = step.record.isAbsent && (step.kind === 'create' || !step.wasAbsent);
    if (becameAbsent) {
      await this.outbox.enqueue({
        type: 'ABSENCE_RECORDED',
        payload: {
          studentId: step.record.studentId,
          sessionId: session.id,
          circleId: session.circleId,
          date: session.date.iso,
        },
      });
    }
  }
}

/** The request contract already refuses repeats; a repeat would plan two writes of one record. */
function assertDistinct(entries: readonly SyncedAttendanceEntry[]): void {
  const students = new Set(entries.map((entry) => entry.studentId));
  const clientIds = new Set(entries.map((entry) => entry.clientRecordId));
  if (students.size !== entries.length || clientIds.size !== entries.length) {
    throw new DomainError(
      'VALIDATION_FAILED',
      'Each student and each clientRecordId may appear only once',
      'validation',
    );
  }
}
