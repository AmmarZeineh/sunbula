import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy, notAllowed } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import {
  NOTIFICATION_OUTBOX,
  type NotificationOutbox,
} from '../../../shared/application/notification-outbox.port';
import { circleArchived, circleNotFound } from '../../../shared/domain/circle-errors';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { LocalDate } from '../../../shared/domain/local-date';
import { assertRecordedAt, assertSessionDateNotInFuture } from '../../../shared/domain/record-time';
import { studentNotFound } from '../../../shared/domain/student-errors';
import { RecordedSessionOpener } from '../../attendance';
import {
  CIRCLE_REPOSITORY,
  type CircleRepository,
} from '../../circles/application/circle.repository.port';
import { MUSHAF_INDEX, type MushafIndex } from '../../quran';
import {
  STUDENT_REPOSITORY,
  type StudentRepository,
  loadStudentForTeachingWrite,
} from '../../students';
import {
  idempotencyKeyReused,
  sessionNotInCircle,
  sessionRefConflict,
  studentNotInCircle,
} from '../domain/errors';
import { Recitation, type RecitationContentInput } from '../domain/recitation';
import { PLACEMENT_HISTORY, type PlacementHistory } from './placement-history.port';
import {
  IdempotencyKeyTakenError,
  RECITATION_REPOSITORY,
  type RecitationRepository,
} from './recitation.repository.port';
import { type RecitationView, viewOf } from './recitation-view';
import { SESSION_CIRCLE_LOOKUP, type SessionCircleLookup } from './session-circle-lookup.port';

export interface SubmitRecitationInput extends RecitationContentInput {
  idempotencyKey: string;
  sessionId?: string | null;
  /** The session by local date (Asia/Damascus) instead of id; opened if missing. */
  sessionDate?: string;
  /** When it was recorded in class, for one sent later (the offline queue). */
  recordedAt?: Date;
}

/** `created` is false when the key named an existing recitation (a retried request). */
export interface SubmitRecitationOutcome {
  view: RecitationView;
  created: boolean;
}

/** Where the recitation is recorded, as decided before the idempotency key is looked up. */
interface Placement {
  studentId: string;
  circleId: string;
  mosqueId: string;
  sessionId: string | null;
  /** Undefined for a live recitation (recorded now). */
  recordedAt?: Date;
}

/**
 * The teacher of the student's current circle, or its mosque's manager, records a recitation
 * of an active student (409 STUDENT_INACTIVE, 409 MOSQUE_DEACTIVATED). The recitation keeps the
 * student's circle and mosque of the moment; a named session must be one of that circle (400
 * SESSION_NOT_IN_CIRCLE). RECITATION_RECORDED is enqueued in the same transaction as the
 * insert, so guardians are notified when it arrives.
 *
 * A recitation recorded in class and sent later gives `recordedAt` and/or `sessionDate` (not
 * with `sessionId`: 400 SESSION_REF_CONFLICT) and is judged at `recordedAt` (default now): 400
 * RECORDED_AT_IN_FUTURE / SESSION_DATE_IN_FUTURE / RECORDED_AT_BEFORE_DATE; the student's
 * circle then (400 STUDENT_NOT_IN_CIRCLE if none; the student may have moved or been
 * deactivated since); AccessPolicy.recordingAccess on that circle (the teacher then, or the
 * mosque's manager now; 403 NOT_ALLOWED), then at arrival 409 CIRCLE_ARCHIVED and 409
 * MOSQUE_DEACTIVATED. A
 * `sessionDate` names that circle's session of the date, opened if missing. Locks Circle (only
 * with a sessionDate) → Session → Student.
 *
 * Idempotent per `idempotencyKey`: a retry with the same key, student, session and content
 * returns the first recitation and enqueues nothing (its own recorder's retry before any other
 * check, so it is answered even after the circle was archived or the mosque deactivated); the key with anything else is 409
 * IDEMPOTENCY_KEY_REUSED (recordedAt is not compared). Runs under the student's row lock, so a
 * double tap is serialized and the second request finds the first; a key raced by two
 * different students' requests loses on the unique index, rolls back, and is answered from the
 * winner's row.
 */
@Injectable()
export class SubmitRecitationUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(RECITATION_REPOSITORY) private readonly recitations: RecitationRepository,
    @Inject(SESSION_CIRCLE_LOOKUP) private readonly sessions: SessionCircleLookup,
    @Inject(PLACEMENT_HISTORY) private readonly placements: PlacementHistory,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
    private readonly sessionOpener: RecordedSessionOpener,
    @Inject(NOTIFICATION_OUTBOX) private readonly outbox: NotificationOutbox,
    @Inject(MUSHAF_INDEX) private readonly mushaf: MushafIndex,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async execute(
    actor: Actor,
    studentId: string,
    input: SubmitRecitationInput,
  ): Promise<SubmitRecitationOutcome> {
    // The session the attempt resolved, for answering a lost race from the winner.
    const attempt = { sessionId: input.sessionId ?? null };
    try {
      return await this.submit(actor, studentId, input, attempt);
    } catch (error) {
      if (!(error instanceof IdempotencyKeyTakenError)) throw error;
      // The transaction that took the key committed before ours rolled back; the actor passed
      // every check in the attempt, so only the comparison with the winner remains.
      const winner = await this.recitations.findByIdempotencyKey(input.idempotencyKey);
      if (!winner) throw error;
      return this.replay(winner, studentId, input, attempt.sessionId);
    }
  }

  @Transactional()
  private async submit(
    actor: Actor,
    studentId: string,
    input: SubmitRecitationInput,
    attempt: { sessionId: string | null },
  ): Promise<SubmitRecitationOutcome> {
    if (input.sessionId != null && input.sessionDate !== undefined) throw sessionRefConflict();
    const retried = await this.ownRetry(actor, studentId, input);
    if (retried) return retried;
    const isLate = input.recordedAt !== undefined || input.sessionDate !== undefined;
    const placement = isLate
      ? await this.placeRecorded(actor, studentId, input)
      : await this.placeLive(actor, studentId, input);
    attempt.sessionId = placement.sessionId;

    const existing = await this.recitations.findByIdempotencyKey(input.idempotencyKey);
    if (existing) return this.replay(existing, placement.studentId, input, placement.sessionId);

    const { sessionId, circleId } = placement;
    const named = input.sessionId == null ? null : await this.sessions.sessionRef(input.sessionId);
    if (input.sessionId != null && named?.circleId !== circleId) throw sessionNotInCircle();
    const recitation = Recitation.create(
      {
        idempotencyKey: input.idempotencyKey,
        studentId: placement.studentId,
        circleId,
        mosqueId: placement.mosqueId,
        sessionId,
        recordedBy: actor.accountId,
        ...(placement.recordedAt === undefined ? {} : { recordedAt: placement.recordedAt }),
        range: input.range,
        grade: input.grade,
        note: input.note ?? null,
        mistakes: input.mistakes,
      },
      this.mushaf,
      this.clock,
    );
    await this.recitations.insert(recitation);
    await this.outbox.enqueue({
      type: 'RECITATION_RECORDED',
      payload: {
        recitationId: recitation.id,
        studentId: recitation.studentId,
        circleId: recitation.circleId,
        from: { ...recitation.range.from },
        to: { ...recitation.range.to },
        grade: recitation.grade,
        // The class's day: the session named by date or id, else the day it was recorded.
        date: input.sessionDate ?? named?.date ?? LocalDate.ofInstant(recitation.recordedAt).iso,
      },
    });
    return { view: viewOf(this.mushaf, recitation), created: true };
  }

  /** Recorded now: the student's current circle, by the current teacher or manager. */
  private async placeLive(
    actor: Actor,
    studentId: string,
    input: SubmitRecitationInput,
  ): Promise<Placement> {
    const student = await loadStudentForTeachingWrite(this.access, this.students, actor, studentId);
    student.assertActive();
    const circleId = student.currentCircleId;
    if (circleId === null) throw new Error(`Active student ${student.id} has no circle`);
    return {
      studentId: student.id,
      circleId,
      mosqueId: student.currentMosqueId,
      sessionId: input.sessionId ?? null,
    };
  }

  /** Recorded in class at `recordedAt` and sent later: judged as things were then. */
  private async placeRecorded(
    actor: Actor,
    studentId: string,
    input: SubmitRecitationInput,
  ): Promise<Placement> {
    const recordedAt = input.recordedAt ?? this.clock.now();
    const date = input.sessionDate === undefined ? undefined : LocalDate.parse(input.sessionDate);
    if (date) assertSessionDateNotInFuture(date, this.clock);
    assertRecordedAt(recordedAt, this.clock, date);

    const placement = await this.placements.placementAt(studentId, recordedAt);
    if (!placement) {
      if (!(await this.students.findById(studentId))) throw studentNotFound();
      throw studentNotInCircle();
    }
    let sessionId = input.sessionId ?? null;
    if (date) {
      // Circle → Session → Student: the circle's lock makes opening the session idempotent.
      const circle = await this.circles.findByIdForUpdate(placement.circleId);
      if (!circle) throw circleNotFound();
      await this.assertMayRecord(actor, circle.id, recordedAt);
      sessionId = (await this.sessionOpener.findOrOpen(circle, date, actor.accountId)).id;
    } else {
      await this.assertMayRecord(actor, placement.circleId, recordedAt);
    }
    const student = await this.students.findByIdForUpdate(studentId);
    if (!student) throw studentNotFound();
    // Under the lock: a move after the unlocked read can only matter for an instant at most a
    // few minutes ahead of now (assertRecordedAt), but it must not slip through.
    const locked = await this.placements.placementAt(student.id, recordedAt);
    if (locked?.circleId !== placement.circleId) throw studentNotInCircle();
    return { studentId: student.id, ...placement, sessionId, recordedAt };
  }

  /**
   * The actor taught the circle at `recordedAt` or manages its mosque now (403 NOT_ALLOWED),
   * and at arrival the circle is active (409 CIRCLE_ARCHIVED) and its mosque is not
   * deactivated (409 MOSQUE_DEACTIVATED).
   */
  private async assertMayRecord(actor: Actor, circleId: string, recordedAt: Date): Promise<void> {
    const access = await this.access.recordingAccess(actor, circleId);
    if (!access.mayRecordAt(recordedAt)) throw notAllowed();
    if (access.isArchived) throw circleArchived();
    await this.access.assertMosqueWritable(access.mosqueId);
  }

  /**
   * A retry by the recitation's own recorder of the request that created it, answered before
   * any check of the student, circle or mosque as they are now: the queue may resend it after
   * the circle was archived or the mosque deactivated. Null when the key is new, another
   * account's or names another submission (the checks below then decide).
   */
  private async ownRetry(
    actor: Actor,
    studentId: string,
    input: SubmitRecitationInput,
  ): Promise<SubmitRecitationOutcome | null> {
    const existing = await this.recitations.findByIdempotencyKey(input.idempotencyKey);
    if (!existing || existing.recordedBy !== actor.accountId) return null;
    const sessionId =
      input.sessionDate === undefined
        ? (input.sessionId ?? null)
        : await this.sessions.sessionOn(existing.circleId, input.sessionDate);
    if (!existing.isSameSubmission(studentId, input, sessionId, this.mushaf)) return null;
    return { view: viewOf(this.mushaf, existing), created: false };
  }

  /** The recitation the key names, if this request repeats the one that created it. */
  private replay(
    existing: Recitation,
    studentId: string,
    input: SubmitRecitationInput,
    sessionId: string | null,
  ): SubmitRecitationOutcome {
    if (!existing.isSameSubmission(studentId, input, sessionId, this.mushaf)) {
      throw idempotencyKeyReused();
    }
    return { view: viewOf(this.mushaf, existing), created: false };
  }
}
