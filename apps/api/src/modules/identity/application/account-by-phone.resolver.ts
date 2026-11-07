import { Inject, Injectable } from '@nestjs/common';
import type { PhoneNumber } from '../../../shared/domain/phone-number';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './account.repository.port';
import { IssueInviteService, type IssuedInvite } from './issue-invite.service';

export interface ResolvedAccount {
  accountId: string;
  /** Only when the account has no password yet; an active account just gains the role. */
  invite?: IssuedInvite;
}

/**
 * Finds or creates the account behind a phone number that is being given a role (manager,
 * teacher, ...). Must run inside the caller's transaction so a failed assignment leaves no
 * account or invite behind.
 */
@Injectable()
export class AccountByPhoneResolver {
  constructor(
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    private readonly invites: IssueInviteService,
  ) {}

  async resolve(phone: PhoneNumber, issuedBy: string): Promise<ResolvedAccount> {
    const account = await this.accounts.upsertByPhone(phone);
    if (account.passwordHash !== null) return { accountId: account.id };
    return { accountId: account.id, invite: await this.invites.issue(account.id, issuedBy) };
  }
}
