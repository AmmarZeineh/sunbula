import { Inject, Injectable } from '@nestjs/common';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './account.repository.port';

/** Read-only facts about an account that other modules need for their rules. */
@Injectable()
export class AccountStatusService {
  constructor(@Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository) {}

  /**
   * Whether the account has redeemed an invite (set a password); false for an unknown id.
   * Locks the account row for the rest of the caller's transaction, so the answer cannot go
   * stale (a redeem in between) before the caller acts on it, e.g. by issuing an invite.
   */
  async hasPasswordForUpdate(accountId: string): Promise<boolean> {
    const account = await this.accounts.findByIdForUpdate(accountId);
    return account !== null && account.passwordHash !== null;
  }
}
