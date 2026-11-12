import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { mosqueActive } from '../domain/errors';
import { lockStudent } from './load-student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';
import { type CreatedTransferCode, TransferCodeIssuer } from './transfer-code-issuer';

/**
 * The platform admin releases a student of a deactivated mosque, whose manager no longer can:
 * the same code rules as CreateTransferCodeUseCase (7 days, single use, newer revokes older).
 * 403 NOT_ALLOWED for anyone else (checked first), 404 STUDENT_NOT_FOUND, and 409 MOSQUE_ACTIVE
 * while the student's current mosque is active (its manager releases it).
 */
@Injectable()
export class AdminCreateTransferCodeUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    private readonly issuer: TransferCodeIssuer,
  ) {}

  @Transactional()
  async execute(actor: Actor, studentId: string): Promise<CreatedTransferCode> {
    await this.access.assertPlatformAdmin(actor);
    const student = await lockStudent(this.students, studentId);
    if (!(await this.access.isMosqueDeactivated(student.currentMosqueId))) throw mosqueActive();
    return this.issuer.issue(student.id, actor.accountId);
  }
}
