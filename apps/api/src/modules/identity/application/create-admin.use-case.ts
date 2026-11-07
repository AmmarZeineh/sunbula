import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { assertPasswordPolicy } from '../domain/account';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './account.repository.port';
import { PASSWORD_HASHER, type PasswordHasher } from './password-hasher.port';

export interface CreateAdminCommand {
  phone: string;
  password: string;
}

/** Bootstrap: creates the account for the phone, or promotes the existing one, as platform admin. */
@Injectable()
export class CreateAdminUseCase {
  constructor(
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    @Inject(PASSWORD_HASHER) private readonly hasher: PasswordHasher,
  ) {}

  /** Returns the account id. */
  async execute(command: CreateAdminCommand): Promise<string> {
    assertPasswordPolicy(command.password);
    const phone = PhoneNumber.parse(command.phone);
    return this.promote(phone, await this.hasher.hash(command.password));
  }

  @Transactional()
  private async promote(phone: PhoneNumber, passwordHash: string): Promise<string> {
    const account = await this.accounts.upsertByPhone(phone);
    account.setPasswordHash(passwordHash);
    account.promoteToPlatformAdmin();
    await this.accounts.save(account);
    return account.id;
  }
}
