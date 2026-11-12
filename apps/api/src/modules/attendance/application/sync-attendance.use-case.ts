import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import {
  AccessPolicy,
  type RecordingAccess,
  notAllowed,
} from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import {
  NOTIFICATION_OUTBOX,
  type NotificationOutbox,
} from '../../../shared/application/notification-outbox.port';
import {
  REVISION_REPOSITORY,
  type RevisionRepository,
} from '../../../shared/application/revision.repository.port';
import { circleArchived, circleNotFound } from '../../../shared/domain/circle-errors';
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
import { type CircleEnrollment, enrollmentCovers } from '../domain/circle-enrollment';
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
  /** When it was recorded, in class or in a later correction (the phone's clock). */
  recordedAt: Date;
}

export interface SyncAttendanceCommand {
  circleId: string;
  /** The session's local date, YYYY-MM-DD (Asia/Damascus). */
  date: string;
  records: readonly SyncedAttendanceEntry[];
}

/**
 * What became of one record: `applied` (created, taken over or corrected), `unchanged` (already
 * applied, the same status, or a manager entry the teacher's record beats) or `rejected` with
 * the error code that refused it.
 */
export type SyncedRecordResult =
  | { clientRecordId: string; outcome: 'applied' | 'unchanged' }
  | { clientRecordId: string; outcome: 'rejected'; code: string };

export interface SyncAttendanceResult {
  sheet: SessionSheet;
  /** One per record, in request order. */
  results: SyncedRecordResult[];
}

/**
 * Codes that refuse only the record they concern; the rest of the class is still applied. Any
 * other error refuses the whole request.
 */
const PER_RECORD_CODES: ReadonlySet<string> = new Set([
  'RECORDED_AT_IN_FUTURE',
  'RECORDED_AT_BEFORE_DATE',
  'NOT_ALLOWED',
  'STUDENT_NOT_IN_CIRCLE',
  'EDIT_WINDOW_CLOSED',
  'IDEMPOTENCY_KEY_REUSED',
]);

/** What one record does, decided before anything is written. */
type Step =
  | { kind: 'create'; entry: SyncedAttendanceEntry }
  | { kind: 'change'; record: AttendanceRecord; change: AttendanceChange; wasAbsent: boolean }
  | { kind: 'unchanged' }
  | { kind: 'rejected'; code: string };

/** What planning needs to know about the session's current state. */
interface PlanContext {
  existing: ReadonlyMap<string, AttendanceRecord>;
  applied: ReadonlyMap<string, ReadonlySet<string>>;
  elsewhere: ReadonlySet<string>;
  enrollments: readonly CircleEnrollment[];
}

/**
 * Attendance recorded in class (or corrected later) and sent later, possibly days later from an
 * offline phone, addressed by circle and date; the date's session is opened when a record needs
 * it (any date up to today).
 *
 * The whole request is refused only for the circle (404), the date (400 INVALID_DATE, 400
 * SESSION_DATE_IN_FUTURE), an actor who neither manages the circle's mosque nor ever taught it
 * (403), or, when no record in it is a retry, the circle's state at arrival (409
 * CIRCLE_ARCHIVED, 409 MOSQUE_DEACTIVATED). Otherwise every record is applied or refused on its
 * own (see SyncedRecordResult), all in one transaction.
 *
 * Each record, in order:
 * 1. its clientRecordId was already applied to the student's record: unchanged, whatever
 *    changed since (even an archived circle or a deactivated mosque);
 * 2. in an archived circle or a deactivated mosque: rejected with that code;
 * 3. judged at its recordedAt: not after now + 5 minutes, not before the date (400 codes); the
 *    actor taught the circle then or manages its mosque now (NOT_ALLOWED); the id is not
 *    another record's (IDEMPOTENCY_KEY_REUSED); the student was in the circle on the date
 *    (STUDENT_NOT_IN_CIRCLE; a move or deactivation since does not matter);
 * 4. no record yet: created;
 * 5. the actor was the circle's teacher at recordedAt and the record is another account's: the
 *    teacher's record replaces it (Revision, no EditWindow);
 * 6. the actor was not the teacher then, the record is the circle's teacher's, and this entry
 *    was made before the teacher's record arrived (arrivedAt): unchanged, the teacher wins;
 * 7. the same status: unchanged; otherwise a correction under EditWindow, the 24 hours running
 *    from the record's recordedAt to this entry's recordedAt (EDIT_WINDOW_CLOSED).
 * ABSENCE_RECORDED is enqueued whenever a student becomes ABSENT, as PUT
 * /sessions/:id/attendance does. Locks Circle → Session → Students (by id). Returns the date's
 * sheet, as GET /circles/:id/sessions/:date shows it, and the per-record results.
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
  async execute(actor: Actor, command: SyncAttendanceCommand): Promise<SyncAttendanceResult> {
    const date = LocalDate.parse(command.date);
    assertSessionDateNotInFuture(date, this.clock);
    assertDistinct(command.records);

    // Lock first, so the checks below see the state the previous writer committed.
    const circle = await this.circles.findByIdForUpdate(command.circleId);
    if (!circle) throw circleNotFound();
    const access = await this.access.recordingAccess(actor, circle.id);
    let session = await this.opener.findLocked(circle, date);
    const studentIds = [...new Set(command.records.map((entry) => entry.studentId))].sort();
    await this.roster.lockStudents(studentIds);

    const context = await this.contextOf(circle, session, command.records);
    const isRetry = (entry: SyncedAttendanceEntry) => {
      const record = context.existing.get(entry.studentId);
      return (
        record !== undefined && context.applied.get(record.id)?.has(entry.clientRecordId) === true
      );
    };
    const closed = await this.closedReason(circle, access);
    if (closed && !command.records.some(isRetry)) throw closed;

    const steps: Step[] = [];
    for (const entry of command.records) {
      if (isRetry(entry)) steps.push({ kind: 'unchanged' });
      else if (closed) steps.push({ kind: 'rejected', code: closed.code });
      else steps.push(this.planOrReject(actor, date, access, context, entry));
    }

    if (session === null && steps.some((step) => step.kind === 'create')) {
      session = await this.opener.open(circle, date, actor.accountId);
    }
    for (const step of steps) if (session) await this.apply(actor, session, step);

    const { sessions, records, roster } = this;
    return {
      sheet: await sessionSheetOn({ sessions, records, roster }, circle, date),
      results: command.records.map((entry, index) => resultOf(entry, steps[index])),
    };
  }

  private async contextOf(
    circle: SessionCircle,
    session: Session | null,
    entries: readonly SyncedAttendanceEntry[],
  ): Promise<PlanContext> {
    const existing = new Map(
      (session ? await this.records.listBySession(session.id) : []).map((record) => [
        record.studentId,
        record,
      ]),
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
    return { existing, applied, elsewhere, enrollments };
  }

  /** Why nothing new may be written now: an archived circle or a deactivated mosque. */
  private async closedReason(
    circle: SessionCircle,
    access: RecordingAccess,
  ): Promise<DomainError | null> {
    if (access.isArchived) return circleArchived();
    try {
      await this.access.assertMosqueWritable(circle.mosqueId);
      return null;
    } catch (error) {
      if (error instanceof DomainError) return error;
      throw error;
    }
  }

  /** Rules 3 to 7; an error that concerns only this record rejects it. */
  private planOrReject(
    actor: Actor,
    date: LocalDate,
    access: RecordingAccess,
    context: PlanContext,
    entry: SyncedAttendanceEntry,
  ): Step {
    try {
      return this.plan(actor, date, access, context, entry);
    } catch (error) {
      if (error instanceof DomainError && PER_RECORD_CODES.has(error.code)) {
        return { kind: 'rejected', code: error.code };
      }
      throw error;
    }
  }

  private plan(
    actor: Actor,
    date: LocalDate,
    access: RecordingAccess,
    context: PlanContext,
    entry: SyncedAttendanceEntry,
  ): Step {
    assertRecordedAt(entry.recordedAt, this.clock, date);
    if (!access.mayRecordAt(entry.recordedAt)) throw notAllowed();
    if (context.elsewhere.has(entry.clientRecordId)) throw clientRecordIdReused();
    const wasInCircle = context.enrollments.some(
      (enrollment) =>
        enrollment.studentId === entry.studentId && enrollmentCovers(enrollment, date),
    );
    if (!wasInCircle) throw studentNotInCircle();

    const record = context.existing.get(entry.studentId);
    if (!record) return { kind: 'create', entry };
    const wasAbsent = record.isAbsent;
    const actorTaught = access.actorTaughtAt(entry.recordedAt);
    if (actorTaught && record.recordedBy !== actor.accountId) {
      const change = record.replaceBy({ ...entry, recordedBy: actor.accountId }, this.clock);
      return { kind: 'change', record, change, wasAbsent };
    }
    if (
      !actorTaught &&
      access.wasTeacherOf(record.recordedBy, record.recordedAt) &&
      entry.recordedAt.getTime() < record.arrivedAt.getTime()
    ) {
      return { kind: 'unchanged' };
    }
    if (record.status === entry.status) return { kind: 'unchanged' };
    EditWindow.assertCanEditAt(actor, record.editable, access.isManager, entry.recordedAt);
    const change = record.correctOffline(entry.status, entry.clientRecordId, this.clock);
    return { kind: 'change', record, change, wasAbsent };
  }

  private async apply(actor: Actor, session: Session, step: Step): Promise<void> {
    if (step.kind === 'unchanged' || step.kind === 'rejected') return;
    const record = step.kind === 'create' ? this.created(actor, session, step.entry) : step.record;
    await this.records.save(record);
    if (step.kind === 'change') {
      await this.revisions.add(
        recordRevision(
          {
            entityType: 'ATTENDANCE',
            entityId: record.id,
            editedBy: actor.accountId,
            ...step.change,
          },
          this.clock,
        ),
      );
    }
    const becameAbsent = record.isAbsent && (step.kind === 'create' || !step.wasAbsent);
    if (becameAbsent) {
      await this.outbox.enqueue({
        type: 'ABSENCE_RECORDED',
        payload: {
          studentId: record.studentId,
          sessionId: session.id,
          circleId: session.circleId,
          date: session.date.iso,
        },
      });
    }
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
}

function resultOf(entry: SyncedAttendanceEntry, step: Step | undefined): SyncedRecordResult {
  const { clientRecordId } = entry;
  if (step?.kind === 'rejected') return { clientRecordId, outcome: 'rejected', code: step.code };
  if (step?.kind === 'create' || step?.kind === 'change') {
    return { clientRecordId, outcome: 'applied' };
  }
  return { clientRecordId, outcome: 'unchanged' };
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
