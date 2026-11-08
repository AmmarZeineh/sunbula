import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { InviteCode } from '../../identity';
import { TransferCode } from '../domain/transfer-code';
import { lockStudent } from './load-student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';
import {
  TRANSFER_CODE_REPOSITORY,
  type TransferCodeRepository,
} from './transfer-code.repository.port';
import { TRANSFER_SETTINGS, type TransferSettings } from './transfer-settings.port';

export interface CreatedTransferCode {
  code: string;
  expiresAt: Date;
}

/**
 * An active guardian, or the manager of the student's current mosque, releases the student: a
 * fresh 7-day code the receiving mosque's manager redeems (handing it over is the family's
 * consent). Older open codes stop working. The manager's request is a write of the mosque (409
 * MOSQUE_DEACTIVATED); a guardian may release a child from a deactivated mosque. A deactivated
 * student is released only by the manager of its last mosque (a guardian gets 409
 * STUDENT_INACTIVE); redeeming the code reactivates it in the receiving mosque.
 */
@Injectable()
export class CreateTransferCodeUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(TRANSFER_CODE_REPOSITORY) private readonly transferCodes: TransferCodeRepository,
    @Inject(TRANSFER_SETTINGS) private readonly settings: TransferSettings,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(actor: Actor, studentId: string): Promise<CreatedTransferCode> {
    // Every write to a student's codes holds the student's lock (see RedeemTransferUseCase).
    const student = await lockStudent(this.students, studentId);
    const role = await this.access.transferReleaseRole(actor, student.id);
    // A manager who is also a guardian is asked as a guardian; for a deactivated student only
    // the manager rule counts.
    const asManager =
      role === 'manager' ||
      (!student.isActive && (await this.access.isManagerOf(actor, student.currentMosqueId)));
    if (asManager) await this.access.assertMosqueWritable(student.currentMosqueId);
    else student.assertActive();

    await this.transferCodes.revokeOpenForStudent(student.id, actor.accountId, this.clock.now());
    const { plain, hash } = InviteCode.generate(this.settings.codePepper);
    const transferCode = TransferCode.issue(
      { studentId: student.id, codeHash: hash, createdBy: actor.accountId },
      this.clock,
    );
    await this.transferCodes.save(transferCode);
    return { code: plain, expiresAt: transferCode.expiresAt };
  }
}
