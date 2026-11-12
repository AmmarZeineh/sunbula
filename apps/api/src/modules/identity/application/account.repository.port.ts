import type { PhoneNumber } from '../../../shared/domain/phone-number';
import type { Account } from '../domain/account';

export interface AccountRepository {
  findByPhone(phone: PhoneNumber): Promise<Account | null>;
  /** Like findByPhone, but locks the account row until the surrounding transaction ends. */
  findByPhoneForUpdate(phone: PhoneNumber): Promise<Account | null>;
  findById(id: string): Promise<Account | null>;
  /** The accounts among the ids that exist, in no particular order. */
  findByIds(ids: readonly string[]): Promise<Account[]>;
  /** Like findById, but locks the account row until the surrounding transaction ends. */
  findByIdForUpdate(id: string): Promise<Account | null>;
  /**
   * Returns the existing account for the phone, or creates one with a null password. Safe
   * against a concurrent creation of the same phone: both callers get the one account.
   */
  upsertByPhone(phone: PhoneNumber): Promise<Account>;
  save(account: Account): Promise<void>;
  /** Every platform admin, in no particular order. */
  listPlatformAdmins(): Promise<Account[]>;
}

export const ACCOUNT_REPOSITORY = Symbol('ACCOUNT_REPOSITORY');
