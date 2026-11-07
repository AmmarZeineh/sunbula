import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import {
  AccountStatusService,
  IssueInviteService,
  type IssuedInvite,
  type WithheldInvite,
} from '../../identity';
import { guardianNotFound } from '../domain/errors';
import {
  GUARDIANSHIP_REPOSITORY,
  type GuardianshipRepository,
} from './guardianship.repository.port';
import { loadStudentForTeachingWrite } from './load-student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

/**
 * Reissues an active guardian's invite (first login or lost access); older codes stop working.
 * When the guardian's roles do not all lie in the student's mosque, no code is handed out:
 * withheld for a passwordless account (its open invite stays valid), 409 ACCOUNT_ALREADY_ACTIVE
 * for one with a password. Resetting a guardian with a password is for the manager only.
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
  async execute(
    actor: Actor,
    studentId: string,
    accountId: string,
  ): Promise<IssuedInvite | WithheldInvite> {
    const student = await loadStudentForTeachingWrite(this.access, this.students, actor, studentId);
    student.assertActive();
    if (!(await this.guardianships.findActive(student.id, accountId))) throw guardianNotFound();
    const hasPassword = await this.accounts.hasPasswordForUpdate(accountId);
    const decision = await this.access.reissueInviteDecision(
      actor,
      { accountId, hasPassword },
      student.currentMosqueId,
    );
    if (decision === 'withhold') return { inviteWithheld: true };
    return this.invites.issue(accountId, actor.accountId);
  }
}
