import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { circleNotFound } from '../../../shared/domain/circle-errors';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { studentNotFound } from '../../../shared/domain/student-errors';
import type { StudentGender } from '../../../shared/domain/student-gender';
import {
  CIRCLE_REPOSITORY,
  type CircleRepository,
} from '../../circles/application/circle.repository.port';
import { AccountByPhoneResolver, type ResolvedAccount } from '../../identity';
import { studentCreationFingerprint } from '../domain/creation-fingerprint';
import { idempotencyKeyReused } from '../domain/errors';
import {
  type GuardianInput,
  Guardianship,
  type ParsedGuardian,
  parseGuardians,
} from '../domain/guardianship';
import { Student } from '../domain/student';
import { type GuardianInvite, inviteOutcome } from './guardian-invite';
import {
  GUARDIANSHIP_REPOSITORY,
  type GuardianshipRepository,
} from './guardianship.repository.port';
import {
  STUDENT_CREATION_KEY_REPOSITORY,
  type StudentCreationKey,
  type StudentCreationKeyRepository,
  StudentCreationKeyTakenError,
} from './student-creation-key.repository.port';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

export interface CreateStudentCommand {
  fullName: string;
  gender: StudentGender;
  guardians: readonly GuardianInput[];
  /** A fresh UUID per student, reused on every retry of the request. */
  idempotencyKey?: string;
}

/** A new student, with what each distinct guardian number got (request order). */
export interface NewStudent {
  created: true;
  student: Student;
  invites: GuardianInvite[];
}

/**
 * The key named a student an earlier request created (a retry): that student, and the guardian
 * numbers only (E.164, request order), since invite codes are shown once.
 */
export interface ReplayedStudent {
  created: false;
  student: Student;
  guardianPhones: string[];
}

export type CreatedStudent = NewStudent | ReplayedStudent;

const byE164 = (a: ParsedGuardian, b: ParsedGuardian) =>
  a.phone.e164 < b.phone.e164 ? -1 : a.phone.e164 > b.phone.e164 ? 1 : 0;

/**
 * The circle's teacher (or the mosque's manager) adds a student with their guardians' numbers
 * and names (a name is kept only for an account that has none, see AccountByPhoneResolver).
 * Guardian accounts are locked in E.164 order, so two requests sharing guardians never
 * deadlock; the answer lists them in request order.
 *
 * Idempotent per optional `idempotencyKey`, like recitations: a retry of the same request (same
 * circle, name, gender and guardians, numbers in any format) returns the first student and writes
 * nothing; the key with anything else is 409 IDEMPOTENCY_KEY_REUSED. Invite codes are stored
 * hashed and shown once, so a retry (a ReplayedStudent) lists only the guardian numbers (reissue
 * codes per guardian). A replay also needs the actor's current view of the student (see
 * replay). Runs under the circle's row lock, so a retry waits for the first request and finds
 * its key; a key raced from another circle loses on the primary key, rolls back and is answered
 * from the winner's row.
 */
@Injectable()
export class CreateStudentUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(GUARDIANSHIP_REPOSITORY) private readonly guardianships: GuardianshipRepository,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
    private readonly accounts: AccountByPhoneResolver,
    @Inject(STUDENT_CREATION_KEY_REPOSITORY) private readonly keys: StudentCreationKeyRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async execute(
    actor: Actor,
    circleId: string,
    command: CreateStudentCommand,
  ): Promise<CreatedStudent> {
    try {
      return await this.create(actor, circleId, command);
    } catch (error) {
      if (!(error instanceof StudentCreationKeyTakenError)) throw error;
      // The transaction that took the key committed before ours rolled back; the actor passed
      // every check in the attempt, so only the comparison with the winner remains.
      const winner = await this.keys.find(error.idempotencyKey);
      if (!winner) throw error;
      return this.replay(actor, winner, circleId, command);
    }
  }

  @Transactional()
  private async create(
    actor: Actor,
    circleId: string,
    command: CreateStudentCommand,
  ): Promise<CreatedStudent> {
    await this.access.assertCanTeach(actor, circleId);
    // Locked so an archive running at the same time waits (or is seen archived after it commits).
    const circle = await this.circles.findByIdForUpdate(circleId);
    if (!circle) throw circleNotFound();
    await this.access.assertMosqueWritable(circle.mosqueId);

    const guardians = parseGuardians(command.guardians);
    const key = command.idempotencyKey;
    if (key !== undefined) {
      const existing = await this.keys.find(key);
      if (existing) return this.replay(actor, existing, circle.id, command);
    }

    const student = Student.create(
      { fullName: command.fullName, gender: command.gender, circle },
      this.clock,
    );
    await this.students.save(student);

    const mayIssueInvite = (accountId: string) =>
      this.access.mayInviteNewRoleHolder(actor, accountId, circle.mosqueId);
    const resolved = new Map<string, ResolvedAccount>();
    for (const person of [...guardians].sort(byE164)) {
      resolved.set(
        person.phone.e164,
        await this.accounts.resolve(person, actor.accountId, { mayIssueInvite }),
      );
    }
    const invites: GuardianInvite[] = [];
    for (const person of guardians) {
      const guardian = resolved.get(person.phone.e164);
      if (!guardian) throw new Error(`Guardian ${person.phone.e164} was not resolved`);
      await this.guardianships.save(
        Guardianship.add(
          { studentId: student.id, accountId: guardian.accountId, addedBy: actor.accountId },
          this.clock,
        ),
      );
      invites.push({ phone: person.phone.e164, ...inviteOutcome(guardian) });
    }

    if (key !== undefined) {
      await this.keys.insert({
        idempotencyKey: key,
        studentId: student.id,
        submissionHash: fingerprintOf(circle.id, command, guardians),
        createdAt: this.clock.now(),
      });
    }
    return { created: true, student, invites };
  }

  /**
   * The student the key names, if this request repeats the one that created it, and only to an
   * actor who still gets the student's current view (403 NOT_ALLOWED otherwise): a late retry
   * after a move or transfer must not show the old teacher where the student is now. Keys do
   * not expire, like recitation keys, whose replay also needs the actor's current access.
   */
  private async replay(
    actor: Actor,
    existing: StudentCreationKey,
    circleId: string,
    command: CreateStudentCommand,
  ): Promise<ReplayedStudent> {
    const guardians = parseGuardians(command.guardians);
    if (existing.submissionHash !== fingerprintOf(circleId, command, guardians)) {
      throw idempotencyKeyReused();
    }
    const student = await this.students.findById(existing.studentId);
    if (!student) throw studentNotFound();
    await this.access.assertCurrentViewOfStudent(actor, student.id);
    return {
      created: false,
      student,
      guardianPhones: guardians.map((person) => person.phone.e164),
    };
  }
}

function fingerprintOf(
  circleId: string,
  command: CreateStudentCommand,
  guardians: readonly ParsedGuardian[],
): string {
  return studentCreationFingerprint({
    circleId,
    fullName: command.fullName,
    gender: command.gender,
    guardians: guardians.map((g) => ({ e164: g.phone.e164, name: g.name })),
  });
}
