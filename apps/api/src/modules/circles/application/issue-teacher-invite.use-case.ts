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
import { CIRCLE_REPOSITORY, type CircleRepository } from './circle.repository.port';
import { loadCircleForManagerWrite } from './load-managed-circle';

/**
 * Reissues the invite of the current teacher who has not set a password yet (first login); older
 * codes stop working. 409 ACCOUNT_ALREADY_ACTIVE for a teacher with a password: only the
 * platform admin resets passwords. When the teacher's roles do not all lie in this mosque, the
 * code is withheld (its open invite stays valid).
 */
@Injectable()
export class IssueTeacherInviteUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
    private readonly invites: IssueInviteService,
    private readonly accounts: AccountStatusService,
  ) {}

  @Transactional()
  async execute(actor: Actor, circleId: string): Promise<IssuedInvite | WithheldInvite> {
    const circle = await loadCircleForManagerWrite(this.access, this.circles, actor, circleId);
    circle.assertActive();
    const accountId = circle.teacherAccountId;
    const hasPassword = await this.accounts.hasPasswordForUpdate(accountId);
    const decision = await this.access.reissueInviteDecision(
      actor,
      { accountId, hasPassword },
      circle.mosqueId,
    );
    if (decision === 'withhold') return { inviteWithheld: true };
    return this.invites.issue(accountId, actor.accountId);
  }
}
