import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import {
  NOTIFICATION_OUTBOX,
  type NotificationOutbox,
} from '../../../shared/application/notification-outbox.port';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { MUSHAF_INDEX, type MushafIndex } from '../../quran';
import {
  STUDENT_REPOSITORY,
  type StudentRepository,
  loadStudentForTeachingWrite,
} from '../../students';
import { idempotencyKeyReused, sessionNotInCircle } from '../domain/errors';
import { Recitation, type RecitationContentInput } from '../domain/recitation';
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
}

/** `created` is false when the key named an existing recitation (a retried request). */
export interface SubmitRecitationOutcome {
  view: RecitationView;
  created: boolean;
}

/**
 * The teacher of the student's current circle, or its mosque's manager, records a recitation
 * of an active student (409 STUDENT_INACTIVE, 409 MOSQUE_DEACTIVATED). The recitation keeps the
 * student's circle and mosque of the moment; a named session must be one of that circle (400
 * SESSION_NOT_IN_CIRCLE). RECITATION_RECORDED is enqueued in the same transaction as the
 * insert.
 *
 * Idempotent per `idempotencyKey`: a retry with the same key, student, session and content
 * returns the first recitation and enqueues nothing; the key with anything else is 409
 * IDEMPOTENCY_KEY_REUSED. Runs under the student's row lock, so a double tap is serialized and
 * the second request finds the first; a key raced by two different students' requests loses
 * on the unique index, rolls back, and is answered from the winner's row.
 */
@Injectable()
export class SubmitRecitationUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(RECITATION_REPOSITORY) private readonly recitations: RecitationRepository,
    @Inject(SESSION_CIRCLE_LOOKUP) private readonly sessions: SessionCircleLookup,
    @Inject(NOTIFICATION_OUTBOX) private readonly outbox: NotificationOutbox,
    @Inject(MUSHAF_INDEX) private readonly mushaf: MushafIndex,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async execute(
    actor: Actor,
    studentId: string,
    input: SubmitRecitationInput,
  ): Promise<SubmitRecitationOutcome> {
    try {
      return await this.submit(actor, studentId, input);
    } catch (error) {
      if (!(error instanceof IdempotencyKeyTakenError)) throw error;
      // The transaction that took the key committed before ours rolled back; the actor passed
      // every check in the attempt, so only the comparison with the winner remains.
      const winner = await this.recitations.findByIdempotencyKey(input.idempotencyKey);
      if (!winner) throw error;
      return this.replay(winner, studentId, input);
    }
  }

  @Transactional()
  private async submit(
    actor: Actor,
    studentId: string,
    input: SubmitRecitationInput,
  ): Promise<SubmitRecitationOutcome> {
    const student = await loadStudentForTeachingWrite(this.access, this.students, actor, studentId);
    student.assertActive();
    const circleId = student.currentCircleId;
    if (circleId === null) throw new Error(`Active student ${student.id} has no circle`);

    const existing = await this.recitations.findByIdempotencyKey(input.idempotencyKey);
    if (existing) return this.replay(existing, student.id, input);

    const sessionId = input.sessionId ?? null;
    if (sessionId !== null && (await this.sessions.circleOf(sessionId)) !== circleId) {
      throw sessionNotInCircle();
    }
    const recitation = Recitation.create(
      {
        idempotencyKey: input.idempotencyKey,
        studentId: student.id,
        circleId,
        mosqueId: student.currentMosqueId,
        sessionId,
        recordedBy: actor.accountId,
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
      },
    });
    return { view: viewOf(this.mushaf, recitation), created: true };
  }

  /** The recitation the key names, if this request repeats the one that created it. */
  private replay(
    existing: Recitation,
    studentId: string,
    input: SubmitRecitationInput,
  ): SubmitRecitationOutcome {
    if (!existing.isSameSubmission(studentId, input, input.sessionId ?? null, this.mushaf)) {
      throw idempotencyKeyReused();
    }
    return { view: viewOf(this.mushaf, existing), created: false };
  }
}
