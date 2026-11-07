import { Inject, Injectable } from '@nestjs/common';
import type { PhoneNumber } from '../../../shared/domain/phone-number';
import { IssueInviteService, type IssuedInvite } from '../../identity';
import {
  ACCOUNT_REPOSITORY,
  type AccountRepository,
} from '../../identity/application/account.repository.port';

export interface ResolvedManager {
  accountId: string;
  /** Only when the account has no password yet; an active account just gains the role. */
  invite?: IssuedInvite;
}

/**
 * Finds or creates the account behind a manager's phone number. Must run inside the
 * caller's transaction so a failed assignment leaves no account or invite behind.
 */
@Injectable()
export class ManagerAccountResolver {
  constructor(
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    private readonly invites: IssueInviteService,
  ) {}

  async resolve(phone: PhoneNumber, issuedBy: string): Promise<ResolvedManager> {
    const account = await this.accounts.upsertByPhone(phone);
    if (account.passwordHash !== null) return { accountId: account.id };
    return { accountId: account.id, invite: await this.invites.issue(account.id, issuedBy) };
  }
}
