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
 * Reissues the current teacher's invite (first login or lost access); older codes stop working.
 * When the teacher's roles do not all lie in this mosque, no code is handed out: withheld for a
 * passwordless account (its open invite stays valid), 409 ACCOUNT_ALREADY_ACTIVE for one with a
 * password (a reset).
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
