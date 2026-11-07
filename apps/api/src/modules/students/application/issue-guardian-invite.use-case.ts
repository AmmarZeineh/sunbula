import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { AccountStatusService, IssueInviteService, type IssuedInvite } from '../../identity';
import { guardianNotFound } from '../domain/errors';
import {
  GUARDIANSHIP_REPOSITORY,
  type GuardianshipRepository,
} from './guardianship.repository.port';
import { loadStudentForTeachingWrite } from './load-student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

/**
 * Reissues an active guardian's invite (first login or lost access); older codes stop working.
 * For a guardian who already has a password this resets the account: only the manager of the
 * student's mosque may, and only when all of the guardian's roles lie in that mosque (409
 * ACCOUNT_ALREADY_ACTIVE otherwise; a teacher always gets 409).
 */
@Injectable()
export class IssueGuardianInviteUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(GUARDIANSHIP_REPOSITORY) private readonly guardianships: GuardianshipRepository,
    private readonly invites: IssueInviteService,
    private readonly accounts: AccountStatusService,
  ) {}

  @Transactional()
  async execute(actor: Actor, studentId: string, accountId: string): Promise<IssuedInvite> {
    const student = await loadStudentForTeachingWrite(this.access, this.students, actor, studentId);
    student.assertActive();
    if (!(await this.guardianships.findActive(student.id, accountId))) throw guardianNotFound();
    const hasPassword = await this.accounts.hasPassword(accountId);
    await this.access.assertCanReissueInvite(
      actor,
      { accountId, hasPassword },
      student.currentMosqueId,
    );
    return this.invites.issue(accountId, actor.accountId);
  }
}
