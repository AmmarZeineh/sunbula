import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { AccountStatusService, IssueInviteService, type IssuedInvite } from '../../identity';
import { CIRCLE_REPOSITORY, type CircleRepository } from './circle.repository.port';
import { loadCircleForManagerWrite } from './load-managed-circle';

/**
 * Reissues the current teacher's invite (first login or lost access); older codes stop working.
 * For a teacher who already has a password this resets the account, so it is refused (409
 * ACCOUNT_ALREADY_ACTIVE) unless all of the teacher's roles lie in this mosque.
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
  async execute(actor: Actor, circleId: string): Promise<IssuedInvite> {
    const circle = await loadCircleForManagerWrite(this.access, this.circles, actor, circleId);
    circle.assertActive();
    const accountId = circle.teacherAccountId;
    const hasPassword = await this.accounts.hasPassword(accountId);
    await this.access.assertCanReissueInvite(actor, { accountId, hasPassword }, circle.mosqueId);
    return this.invites.issue(accountId, actor.accountId);
  }
}
