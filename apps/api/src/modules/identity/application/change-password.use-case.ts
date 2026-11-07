import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { DomainError } from '../../../shared/domain/domain-error';
import { assertPasswordPolicy, type Account } from '../domain/account';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './account.repository.port';
import { PASSWORD_HASHER, type PasswordHasher } from './password-hasher.port';
import {
  REFRESH_TOKEN_REPOSITORY,
  type RefreshTokenRepository,
} from './refresh-token.repository.port';

export interface ChangePasswordCommand {
  currentPassword: string;
  newPassword: string;
}

/** Changes the caller's password and signs out every session (all refresh tokens). */
@Injectable()
export class ChangePasswordUseCase {
  constructor(
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    @Inject(REFRESH_TOKEN_REPOSITORY) private readonly refreshTokens: RefreshTokenRepository,
    @Inject(PASSWORD_HASHER) private readonly hasher: PasswordHasher,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async execute(actor: Actor, command: ChangePasswordCommand): Promise<void> {
    const account = await this.accounts.findById(actor.accountId);
    const valid =
      !!account?.passwordHash &&
      (await this.hasher.verify(account.passwordHash, command.currentPassword));
    if (!account || !valid) {
      throw new DomainError('INVALID_CREDENTIALS', 'Current password is wrong', 'unauthorized');
    }
    assertPasswordPolicy(command.newPassword);
    account.setPasswordHash(await this.hasher.hash(command.newPassword));
    await this.persist(account);
  }

  @Transactional()
  private async persist(account: Account): Promise<void> {
    await this.accounts.save(account);
    await this.refreshTokens.revokeAllForAccount(account.id, this.clock.now());
  }
}
