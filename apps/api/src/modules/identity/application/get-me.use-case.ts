import { Inject, Injectable } from '@nestjs/common';
import type { Actor } from '../../../shared/application/actor';
import type { Role } from '../../../shared/application/role-source';
import { RoleSourceRegistry } from '../../../shared/application/role-source.registry';
import { unauthenticatedError } from '../../../shared/domain/unauthenticated.error';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './account.repository.port';

export interface Me {
  accountId: string;
  phone: string;
  fullName: string | null;
  roles: Role[];
}

@Injectable()
export class GetMeUseCase {
  constructor(
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    private readonly roles: RoleSourceRegistry,
  ) {}

  async execute(actor: Actor): Promise<Me> {
    const account = await this.accounts.findById(actor.accountId);
    // A valid token for a missing account is treated like no token at all.
    if (!account) throw unauthenticatedError();
    return {
      accountId: account.id,
      phone: account.phone,
      fullName: account.fullName,
      roles: await this.roles.listRoles(account.id),
    };
  }
}
