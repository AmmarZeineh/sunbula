import { Inject, Injectable } from '@nestjs/common';
import type { Role, RoleSource } from '../../../shared/application/role-source';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './account.repository.port';

/** Contributes `{ role: 'ADMIN' }` for platform admins. */
@Injectable()
export class AdminRoleSource implements RoleSource {
  constructor(@Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository) {}

  async listRoles(accountId: string): Promise<Role[]> {
    const account = await this.accounts.findById(accountId);
    return account?.isPlatformAdmin ? [{ role: 'ADMIN' }] : [];
  }
}
