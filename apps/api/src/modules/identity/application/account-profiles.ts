import { Inject, Injectable } from '@nestjs/common';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './account.repository.port';

/** Who holds a role, as shown next to it (a mosque's manager, a circle's teacher, ...). */
export interface AccountProfile {
  accountId: string;
  /** E.164. */
  phone: string;
  /** Null for an account nobody has named yet. */
  fullName: string | null;
  /** False until the account's owner redeems an invite and sets a password. */
  hasPassword: boolean;
}

/**
 * Read-only lookup of the phone and name behind account ids, for other modules' responses.
 * The ids are foreign keys, so a missing account is a bug (thrown), not a client error.
 */
@Injectable()
export class AccountProfiles {
  constructor(@Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository) {}

  async byId(id: string): Promise<AccountProfile> {
    const [entry] = await this.attach([id], (accountId) => accountId);
    if (!entry) throw new Error(`Account ${id} not found`);
    return entry[1];
  }

  /** Pairs each item with the profile of the account it names, in one query, keeping order. */
  async attach<T>(
    items: readonly T[],
    accountIdOf: (item: T) => string,
  ): Promise<[T, AccountProfile][]> {
    const ids = [...new Set(items.map(accountIdOf))];
    const accounts = await this.accounts.findByIds(ids);
    const byId = new Map(
      accounts.map((a) => [
        a.id,
        {
          accountId: a.id,
          phone: a.phone,
          fullName: a.fullName,
          hasPassword: a.passwordHash !== null,
        },
      ]),
    );
    return items.map((item) => {
      const profile = byId.get(accountIdOf(item));
      if (!profile) throw new Error(`Account ${accountIdOf(item)} not found`);
      return [item, profile];
    });
  }
}
