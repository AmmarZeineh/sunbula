import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { DomainError } from '../../../shared/domain/domain-error';
import { assertPasswordPolicy } from '../domain/account';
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

/**
 * Changes the caller's password and signs out every session (all refresh tokens). The two
 * argon2 operations run before the transaction; the write then goes to the account row locked
 * in it, so a concurrent edit (a rename, a promotion) is kept, and a password that changed after
 * it was checked (another change, a reset) refuses the request.
 */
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
    const checkedHash = account?.passwordHash ?? null;
    const valid =
      checkedHash !== null && (await this.hasher.verify(checkedHash, command.currentPassword));
    if (!account || !valid) throw invalidCurrentPassword();
    assertPasswordPolicy(command.newPassword);
    const newHash = await this.hasher.hash(command.newPassword);
    if (!(await this.persist(account.id, checkedHash, newHash))) throw invalidCurrentPassword();
  }

  /** False, writing nothing, when the password is no longer the one that was checked. */
  @Transactional()
  private async persist(accountId: string, checkedHash: string, newHash: string): Promise<boolean> {
    const account = await this.accounts.findByIdForUpdate(accountId);
    if (account?.passwordHash !== checkedHash) return false;
    account.setPasswordHash(newHash);
    await this.accounts.save(account);
    await this.refreshTokens.revokeAllForAccount(account.id, this.clock.now());
    return true;
  }
}

function invalidCurrentPassword(): DomainError {
  return new DomainError('INVALID_CREDENTIALS', 'Current password is wrong', 'unauthorized');
}
