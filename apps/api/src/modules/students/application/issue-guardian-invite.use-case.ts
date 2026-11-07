import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { IssueInviteService, type IssuedInvite } from '../../identity';
import { guardianNotFound } from '../domain/errors';
import {
  GUARDIANSHIP_REPOSITORY,
  type GuardianshipRepository,
} from './guardianship.repository.port';
import { loadStudentForTeachingWrite } from './load-student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

/**
 * Reissues an active guardian's invite (first login or lost access), even when the account
 * already has a password; older codes stop working.
 */
@Injectable()
export class IssueGuardianInviteUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(GUARDIANSHIP_REPOSITORY) private readonly guardianships: GuardianshipRepository,
    private readonly invites: IssueInviteService,
  ) {}

  @Transactional()
  async execute(actor: Actor, studentId: string, accountId: string): Promise<IssuedInvite> {
    const student = await loadStudentForTeachingWrite(this.access, this.students, actor, studentId);
    student.assertActive();
    if (!(await this.guardianships.findActive(student.id, accountId))) throw guardianNotFound();
    return this.invites.issue(accountId, actor.accountId);
  }
}
