import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { releaseNeedsAdmin } from '../domain/errors';
import { lockStudent } from './load-student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';
import { type CreatedTransferCode, TransferCodeIssuer } from './transfer-code-issuer';

/**
 * The manager of the student's current mosque releases the student, active or deactivated (a
 * deactivated student keeps its last mosque): a fresh 7-day code the receiving mosque's manager
 * redeems; older open codes stop working. Guardians only view. While the mosque is deactivated
 * the request is refused with 409 MOSQUE_DEACTIVATED (the platform admin releases its students,
 * AdminCreateTransferCodeUseCase).
 */
@Injectable()
export class CreateTransferCodeUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    private readonly issuer: TransferCodeIssuer,
  ) {}

  @Transactional()
  async execute(actor: Actor, studentId: string): Promise<CreatedTransferCode> {
    const student = await lockStudent(this.students, studentId);
    await this.access.assertCanReleaseStudent(actor, student.id);
    if (await this.access.isMosqueDeactivated(student.currentMosqueId)) throw releaseNeedsAdmin();
    return this.issuer.issue(student.id, actor.accountId);
  }
}
