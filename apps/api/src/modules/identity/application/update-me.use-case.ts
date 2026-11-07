import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import type { Actor } from '../../../shared/application/actor';
import { unauthenticatedError } from '../../../shared/domain/unauthenticated.error';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './account.repository.port';

export interface UpdateMeCommand {
  fullName: string;
}

/** The owner renames their own account; the only way to change a name once it is set. */
@Injectable()
export class UpdateMeUseCase {
  constructor(@Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository) {}

  @Transactional()
  async execute(actor: Actor, command: UpdateMeCommand): Promise<void> {
    // Locked so the save cannot write back a stale password hash from a concurrent change.
    const account = await this.accounts.findByIdForUpdate(actor.accountId);
    if (!account) throw unauthenticatedError();
    account.rename(command.fullName);
    await this.accounts.save(account);
  }
}
