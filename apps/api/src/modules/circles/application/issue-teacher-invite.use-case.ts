import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { IssueInviteService, type IssuedInvite } from '../../identity';
import { CIRCLE_REPOSITORY, type CircleRepository } from './circle.repository.port';
import { loadCircleForManagerWrite } from './load-managed-circle';

/** Reissues the current teacher's invite (first login or lost access); older codes stop working. */
@Injectable()
export class IssueTeacherInviteUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
    private readonly invites: IssueInviteService,
  ) {}

  @Transactional()
  async execute(actor: Actor, circleId: string): Promise<IssuedInvite> {
    const circle = await loadCircleForManagerWrite(this.access, this.circles, actor, circleId);
    circle.assertActive();
    return this.invites.issue(circle.teacherAccountId, actor.accountId);
  }
}
