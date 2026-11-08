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
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { DomainError } from '../../../shared/domain/domain-error';
import { EditWindow } from '../../../shared/domain/edit-window';
import type { AttendanceStatus } from '../../../shared/domain/labels.ar';
import { recordRevision } from '../../../shared/domain/revision';
import { AttendanceRecord } from '../domain/attendance-record';
import { enrollmentCovers } from '../domain/circle-enrollment';
import { sessionNotFound, studentInactive, studentNotInCircle } from '../domain/errors';
import type { Session } from '../domain/session';
import {
  ATTENDANCE_RECORD_REPOSITORY,
  type AttendanceRecordRepository,
} from './attendance-record.repository.port';
import { ATTENDANCE_ROSTER, type AttendanceRoster } from './attendance-roster.port';
import { SESSION_REPOSITORY, type SessionRepository } from './session.repository.port';

export interface AttendanceEntry {
  studentId: string;
  status: AttendanceStatus;
}

/** What saving one entry does, decided before anything is written. */
type Step =
  | { kind: 'create'; record: AttendanceRecord }
  | { kind: 'correct'; record: AttendanceRecord; before: AttendanceStatus; after: AttendanceStatus }
  | { kind: 'unchanged'; record: AttendanceRecord };

/**
 * The circle's teacher or its mosque's manager records the session's attendance (an upsert per
 * student). Every student must have been enrolled in the circle on the session date (400
 * STUDENT_NOT_IN_CIRCLE); a new record also needs the student to still belong to the session's
 * mosque (400 STUDENT_NOT_IN_CIRCLE after a transfer away) and to be ACTIVE (409
 * STUDENT_INACTIVE). Corrections of existing records skip both: they are the mosque's own
 * records, governed by EditWindow alone (so a correction into ABSENT for a since-deactivated
 * or transferred student still enqueues ABSENCE_RECORDED).
 * Changing a record's status is a correction: EditWindow decides (the recorder within 24 hours,
 * the manager of the record's mosque any time) and a Revision is written. Saving the same
 * status again is a no-op (no revision, no event, no EditWindow check), so a retried request
 * changes nothing.
 *
 * ABSENCE_RECORDED is enqueued, in this transaction, whenever a student becomes ABSENT: a new
 * ABSENT record or a correction from another status into ABSENT (the brief's rule; the plan's
 * "edits never notify" applies to recitation corrections). Runs under the session's row lock,
 * so a double tap is serialized and the second save is a no-op. All or nothing: every entry is
 * checked before any is written.
 */
@Injectable()
export class SaveAttendanceUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(SESSION_REPOSITORY) private readonly sessions: SessionRepository,
    @Inject(ATTENDANCE_RECORD_REPOSITORY) private readonly records: AttendanceRecordRepository,
    @Inject(ATTENDANCE_ROSTER) private readonly roster: AttendanceRoster,
    @Inject(REVISION_REPOSITORY) private readonly revisions: RevisionRepository,
    @Inject(NOTIFICATION_OUTBOX) private readonly outbox: NotificationOutbox,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(
    actor: Actor,
    sessionId: string,
    entries: readonly AttendanceEntry[],
  ): Promise<AttendanceRecord[]> {
    const session = await this.sessions.findByIdForUpdate(sessionId);
    if (!session) throw sessionNotFound();
    await this.access.assertCanTeach(actor, session.circleId);
    await this.access.assertMosqueWritable(session.mosqueId);
    const steps = await this.plan(actor, session, entries);
    for (const step of steps) await this.apply(actor, session, step);
    return steps.map((step) => step.record);
  }

  private async plan(
    actor: Actor,
    session: Session,
    entries: readonly AttendanceEntry[],
  ): Promise<Step[]> {
    const date = session.date;
    const enrollments = await this.roster.enrollmentsInCircle(
      session.circleId,
      entries.map((entry) => entry.studentId),
    );
    const existing = new Map(
      (await this.records.listBySession(session.id)).map((record) => [record.studentId, record]),
    );
    const managerOf = new Map<string, boolean>();
    const steps: Step[] = [];
    const seen = new Set<string>();
    for (const { studentId, status } of entries) {
      // The request contract already refuses this; a repeat would plan two inserts.
      if (seen.has(studentId)) {
        throw new DomainError(
          'VALIDATION_FAILED',
          'Each student may appear only once',
          'validation',
        );
      }
      seen.add(studentId);
      const covering = enrollments.find(
        (enrollment) => enrollment.studentId === studentId && enrollmentCovers(enrollment, date),
      );
      if (!covering) throw studentNotInCircle();
      const record = existing.get(studentId);
      if (!record) {
        // A student who left for another mosque gets no new records (or absence notices) from
        // the old one, even for a backdated session their old enrollment covers.
        if (covering.studentCurrentMosqueId !== session.mosqueId) throw studentNotInCircle();
        if (covering.studentStatus !== 'ACTIVE') throw studentInactive();
        const created = AttendanceRecord.record(
          {
            sessionId: session.id,
            studentId,
            mosqueId: session.mosqueId,
            status,
            recordedBy: actor.accountId,
          },
          this.clock,
        );
        steps.push({ kind: 'create', record: created });
        continue;
      }
      if (record.status === status) {
        steps.push({ kind: 'unchanged', record });
        continue;
      }
      if (!managerOf.has(record.mosqueId)) {
        managerOf.set(record.mosqueId, await this.access.isManagerOf(actor, record.mosqueId));
      }
      EditWindow.assertCanEdit(
        actor,
        record.editable,
        managerOf.get(record.mosqueId) === true,
        this.clock,
      );
      steps.push({ kind: 'correct', record, before: record.status, after: status });
    }
    return steps;
  }

  private async apply(actor: Actor, session: Session, step: Step): Promise<void> {
    if (step.kind === 'unchanged') return;
    if (step.kind === 'correct') {
      step.record.correct(step.after, this.clock);
      await this.records.save(step.record);
      await this.revisions.add(
        recordRevision(
          {
            entityType: 'ATTENDANCE',
            entityId: step.record.id,
            editedBy: actor.accountId,
            before: { status: step.before },
            after: { status: step.after },
          },
          this.clock,
        ),
      );
    } else {
      await this.records.save(step.record);
    }
    if (step.record.isAbsent) {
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
