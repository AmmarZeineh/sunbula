import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import type { Role } from '../../../shared/application/role-source';
import { RoleSourceRegistry } from '../../../shared/application/role-source.registry';
import { accountNotFound } from '../../../shared/domain/account-errors';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './account.repository.port';

/** What the platform admin sees of an account before helping its owner get in. */
export interface AccountSummary {
  accountId: string;
  /** E.164. */
  phone: string;
  fullName: string | null;
  /** The account has redeemed an invite (set a password). */
  hasPassword: boolean;
  /** As GET /me lists them: only roles in active mosques and circles. */
  roles: Role[];
}

/** The platform admin looks an account up by any format of its phone number. */
@Injectable()
export class FindAccountByPhoneUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    private readonly roles: RoleSourceRegistry,
  ) {}

  async execute(actor: Actor, rawPhone: string): Promise<AccountSummary> {
    await this.access.assertPlatformAdmin(actor);
    const account = await this.accounts.findByPhone(PhoneNumber.parse(rawPhone));
    if (!account) throw accountNotFound();
    return {
      accountId: account.id,
      phone: account.phone,
      fullName: account.fullName,
      hasPassword: account.passwordHash !== null,
      roles: await this.roles.listRoles(account.id),
    };
  }
}
