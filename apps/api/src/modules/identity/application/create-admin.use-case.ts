import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { assertPasswordPolicy, normalizePersonName } from '../domain/account';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './account.repository.port';
import { PASSWORD_HASHER, type PasswordHasher } from './password-hasher.port';

export interface CreateAdminCommand {
  phone: string;
  password: string;
  fullName: string;
}

/**
 * Bootstrap: creates the account for the phone, or promotes the existing one, as platform admin.
 * The name is written only when the account has none (its owner renames it via PATCH /me).
 */
@Injectable()
export class CreateAdminUseCase {
  constructor(
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    @Inject(PASSWORD_HASHER) private readonly hasher: PasswordHasher,
  ) {}

  /** Returns the account id. */
  async execute(command: CreateAdminCommand): Promise<string> {
    assertPasswordPolicy(command.password);
    const fullName = normalizePersonName(command.fullName);
    const phone = PhoneNumber.parse(command.phone);
    return this.promote(phone, fullName, await this.hasher.hash(command.password));
  }

  @Transactional()
  private async promote(
    phone: PhoneNumber,
    fullName: string,
    passwordHash: string,
  ): Promise<string> {
    await this.accounts.upsertByPhone(phone);
    // Changed on the row locked for this transaction, so a concurrent edit is not overwritten.
    const account = await this.accounts.findByPhoneForUpdate(phone);
    if (!account) throw new Error(`Account for ${phone.e164} vanished after upsert`);
    if (account.fullName === null) account.rename(fullName);
    account.setPasswordHash(passwordHash);
    account.promoteToPlatformAdmin();
    await this.accounts.save(account);
    return account.id;
  }
}
