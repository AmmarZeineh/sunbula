import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../../shared/application/access-policy';
import type { Actor } from '../../../../shared/application/actor';
import { accountNotFound } from '../../../../shared/domain/account-errors';
import { CLOCK, type Clock } from '../../../../shared/domain/clock';
import { ACCOUNT_REPOSITORY, type AccountRepository } from '../account.repository.port';
import {
  REFRESH_TOKEN_REPOSITORY,
  type RefreshTokenRepository,
} from '../refresh-token.repository.port';
import { cannotRevokeSelf } from './admin-view';

/**
 * Removes an admin: never yourself (409 CANNOT_REVOKE_SELF) and never the owner admin
 * (403 OWNER_ADMIN). Its refresh tokens are revoked; its access token stops working at once
 * because admin checks read the database. Its other roles are kept.
 */
@Injectable()
export class RevokeAdminUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    @Inject(REFRESH_TOKEN_REPOSITORY) private readonly tokens: RefreshTokenRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(actor: Actor, accountId: string): Promise<void> {
    await this.access.assertPlatformAdmin(actor);
    if (accountId === actor.accountId) throw cannotRevokeSelf();
    const account = await this.accounts.findByIdForUpdate(accountId);
    if (!account?.isPlatformAdmin) throw accountNotFound();
    account.demoteFromPlatformAdmin();
    await this.accounts.save(account);
    await this.tokens.revokeAllForAccount(account.id, this.clock.now());
  }
}
