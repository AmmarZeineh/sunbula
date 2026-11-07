import { Inject, Injectable } from '@nestjs/common';
import type { PhoneNumber } from '../../../shared/domain/phone-number';
import { normalizePersonName } from '../domain/account';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './account.repository.port';
import { IssueInviteService, type IssuedInvite } from './issue-invite.service';

/** The person being given a role: their phone and the name the actor knows them by. */
export interface PersonByPhone {
  phone: PhoneNumber;
  name: string;
}

export interface ResolvedAccount {
  accountId: string;
  /** Only when the account has no password yet; an active account just gains the role. */
  invite?: IssuedInvite;
  /**
   * The account has no password, but the caller's `mayIssueInvite` refused a code: the role is
   * given, no code is issued and the account's open invite stays valid.
   */
  inviteWithheld?: true;
}

export interface ResolveOptions {
  /**
   * Asked before issuing a code for a passwordless account, before the new role is attached.
   * Omitted (platform admin assigning a manager): always issue.
   */
  mayIssueInvite?: (accountId: string) => Promise<boolean>;
}

/**
 * Finds or creates the account behind a phone number that is being given a role (manager,
 * teacher, ...). Must run inside the caller's transaction so a failed assignment leaves no
 * account or invite behind.
 *
 * Name ownership: the supplied name is written only to a new account or one without a name. A
 * name already on the account belongs to its owner (who changes it via PATCH /me) and is never
 * overwritten by someone else's request.
 */
@Injectable()
export class AccountByPhoneResolver {
  constructor(
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    private readonly invites: IssueInviteService,
  ) {}

  async resolve(
    { phone, name }: PersonByPhone,
    issuedBy: string,
    options: ResolveOptions = {},
  ): Promise<ResolvedAccount> {
    const fullName = normalizePersonName(name);
    await this.accounts.upsertByPhone(phone);
    // Locked before deciding, so the name, the password state and the invite decision cannot
    // go stale (a concurrent redeem, or another request giving this account a role, waits).
    const account = await this.accounts.findByPhoneForUpdate(phone);
    if (!account) throw new Error(`Account for ${phone.e164} vanished after upsert`);
    if (account.fullName === null) {
      account.rename(fullName);
      await this.accounts.save(account);
    }
    if (account.passwordHash !== null) return { accountId: account.id };
    if (options.mayIssueInvite && !(await options.mayIssueInvite(account.id))) {
      return { accountId: account.id, inviteWithheld: true };
    }
    return { accountId: account.id, invite: await this.invites.issue(account.id, issuedBy) };
  }
}
