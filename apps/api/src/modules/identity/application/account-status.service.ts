import { Inject, Injectable } from '@nestjs/common';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './account.repository.port';

/** Read-only facts about an account that other modules need for their rules. */
@Injectable()
export class AccountStatusService {
  constructor(@Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository) {}

  /** Whether the account has redeemed an invite (set a password). False for an unknown id. */
  async hasPassword(accountId: string): Promise<boolean> {
    const account = await this.accounts.findById(accountId);
    return account !== null && account.passwordHash !== null;
  }
}
