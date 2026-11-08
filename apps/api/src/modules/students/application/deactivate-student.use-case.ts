import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import type { Student } from '../domain/student';
import { loadStudentForManagerWrite } from './load-student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';
import {
  TRANSFER_CODE_REPOSITORY,
  type TransferCodeRepository,
} from './transfer-code.repository.port';

/**
 * The manager deactivates a student: the open enrollment ends and the student leaves its
 * circle but stays listed in the mosque. Nothing is deleted. Its open transfer codes are
 * revoked (by the manager) in the same write, so a code the family made before cannot
 * reactivate it elsewhere: only the manager may release a deactivated student. Idempotent: a
 * repeated call changes nothing, and keeps the codes the manager made since.
 */
@Injectable()
export class DeactivateStudentUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(TRANSFER_CODE_REPOSITORY) private readonly transferCodes: TransferCodeRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(actor: Actor, studentId: string): Promise<Student> {
    // The student's lock also covers its codes (see RedeemTransferUseCase).
    const student = await loadStudentForManagerWrite(this.access, this.students, actor, studentId);
    if (!student.isActive) return student;
    student.deactivate(this.clock);
    await this.students.save(student);
    await this.transferCodes.revokeOpenForStudent(student.id, actor.accountId, this.clock.now());
    return student;
  }
}
