import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { guardianNotFound } from '../domain/errors';
import { assertCanRemoveGuardian } from '../domain/guardianship';
import {
  GUARDIANSHIP_REPOSITORY,
  type GuardianshipRepository,
} from './guardianship.repository.port';
import { loadStudentForTeachingWrite } from './load-student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

/**
 * Ends a guardianship (the row stays, with removedAt): the account loses the GUARDIAN role and
 * access to the student. Also allowed for a deactivated student (by its last mosque's manager),
 * so a wrong number can always be taken off. The last guardian cannot be removed.
 */
@Injectable()
export class RemoveGuardianUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(GUARDIANSHIP_REPOSITORY) private readonly guardianships: GuardianshipRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(actor: Actor, studentId: string, accountId: string): Promise<void> {
    const student = await loadStudentForTeachingWrite(this.access, this.students, actor, studentId);
    const guardianship = await this.guardianships.findActive(student.id, accountId);
    if (!guardianship) throw guardianNotFound();
    assertCanRemoveGuardian(await this.guardianships.countActive(student.id));
    guardianship.remove(this.clock);
    await this.guardianships.save(guardianship);
  }
}
