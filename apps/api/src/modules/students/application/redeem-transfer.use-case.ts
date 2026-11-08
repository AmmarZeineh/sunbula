import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import {
  REVISION_REPOSITORY,
  type RevisionRepository,
} from '../../../shared/application/revision.repository.port';
import { circleNotFound } from '../../../shared/domain/circle-errors';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import {
  CIRCLE_REPOSITORY,
  type CircleRepository,
} from '../../circles/application/circle.repository.port';
import { InviteCode } from '../../identity';
import { invalidTransferCode } from '../domain/errors';
import type { Student } from '../domain/student';
import { lockStudent } from './load-student';
import { placementOf, reactivationRevision } from './reactivation-revision';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';
import {
  TRANSFER_CODE_REPOSITORY,
  type TransferCodeRepository,
} from './transfer-code.repository.port';
import { TRANSFER_SETTINGS, type TransferSettings } from './transfer-settings.port';

export interface RedeemTransferCommand {
  code: string;
  circleId: string;
}

/**
 * The manager of the receiving mosque enrolls a released student in one of its active circles
 * with the family's transfer code: the old enrollment ends (a deactivated student has none and
 * becomes ACTIVE again, with a STUDENT Revision as for a reactivation), a new one opens, the
 * student's current mosque and circle change; guardians stay. The old mosque keeps its history (see AccessPolicy.studentViewScope /
 * canViewRecord).
 *
 * Errors, in order: 404/403 for the target mosque, 409 MOSQUE_DEACTIVATED, 400
 * INVALID_TRANSFER_CODE, 409 TRANSFER_CODE_REVOKED / _USED / _EXPIRED, 404 CIRCLE_NOT_FOUND,
 * 400 SAME_MOSQUE, 400 CIRCLE_NOT_IN_MOSQUE, 409 CIRCLE_ARCHIVED. Any error rolls the
 * transaction back, so the code stays usable. Wrong codes are throttled per account at the
 * route.
 */
@Injectable()
export class RedeemTransferUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
    @Inject(TRANSFER_CODE_REPOSITORY) private readonly transferCodes: TransferCodeRepository,
    @Inject(REVISION_REPOSITORY) private readonly revisions: RevisionRepository,
    @Inject(TRANSFER_SETTINGS) private readonly settings: TransferSettings,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(actor: Actor, mosqueId: string, command: RedeemTransferCommand): Promise<Student> {
    await this.access.assertManagerOf(actor, mosqueId);
    await this.access.assertMosqueWritable(mosqueId);

    const codeHash = InviteCode.hash(command.code, this.settings.codePepper);
    const presented = await this.transferCodes.findByCodeHash(codeHash);
    if (!presented) throw invalidTransferCode();

    // Lock order: the student, then the target circle (as MoveStudentUseCase). The code row is
    // not locked: every write to a student's codes holds the student's lock, so reading the
    // code again after taking it sees what the previous redeem or new code committed.
    const student = await lockStudent(this.students, presented.studentId);
    const transferCode = await this.transferCodes.findByCodeHash(codeHash);
    if (!transferCode) throw invalidTransferCode();
    transferCode.redeem(this.clock);

    // Locked so an archive of the target running at the same time cannot miss this student.
    const circle = await this.circles.findByIdForUpdate(command.circleId);
    if (!circle) throw circleNotFound();
    const wasActive = student.isActive;
    const before = placementOf(student);
    student.transferTo(mosqueId, circle, this.clock);

    await this.transferCodes.save(transferCode);
    await this.students.save(student);
    if (!wasActive) {
      await this.revisions.add(reactivationRevision(student, before, actor.accountId, this.clock));
    }
    return student;
  }
}
