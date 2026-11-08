import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { accountNotFound } from '../../../shared/domain/account-errors';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './account.repository.port';
import { IssueInviteService, type IssuedInvite } from './issue-invite.service';

/**
 * The platform admin issues a fresh invite for any account but a platform admin's: a first
 * login whose invite expired or was locked (also when every mosque's own route withholds it,
 * e.g. a teacher in one mosque who is a guardian in another), or a lost-access reset of an
 * account that has a password. Older codes stop working; the invite records the admin as
 * `issuedBy`.
 */
@Injectable()
export class AdminIssueInviteUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    private readonly invites: IssueInviteService,
  ) {}

  @Transactional()
  async execute(actor: Actor, accountId: string): Promise<IssuedInvite> {
    await this.access.assertPlatformAdmin(actor);
    // Locked before the admin check, so a concurrent promotion cannot slip in between.
    const account = await this.accounts.findByIdForUpdate(accountId);
    if (!account) throw accountNotFound();
    await this.access.assertAdminMayInvite(account.id);
    return this.invites.issue(account.id, actor.accountId);
  }
}
