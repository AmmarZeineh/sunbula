import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../../shared/application/access-policy';
import type { Actor } from '../../../../shared/application/actor';
import { accountNotFound } from '../../../../shared/domain/account-errors';
import { ownerAdmin } from '../../domain/account';
import { ACCOUNT_REPOSITORY, type AccountRepository } from '../account.repository.port';
import { IssueInviteService, type IssuedInvite } from '../issue-invite.service';

/**
 * A new code for an admin who lost their password or whose code expired. Older codes stop
 * working. The owner admin's password is reset only on the server (403 OWNER_ADMIN).
 */
@Injectable()
export class ReissueAdminInviteUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    private readonly invites: IssueInviteService,
  ) {}

  @Transactional()
  async execute(actor: Actor, accountId: string): Promise<IssuedInvite> {
    await this.access.assertPlatformAdmin(actor);
    const account = await this.accounts.findByIdForUpdate(accountId);
    if (!account?.isPlatformAdmin) throw accountNotFound();
    if (account.isOwnerAdmin) throw ownerAdmin();
    return this.invites.issue(account.id, actor.accountId, 'ADMIN');
  }
}
