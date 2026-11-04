import { Inject, Injectable } from '@nestjs/common';
import { DomainError } from '../../../shared/domain/domain-error';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './account.repository.port';
import { PASSWORD_HASHER, type PasswordHasher } from './password-hasher.port';
import { TokenIssuer, type TokenPair } from './token-issuer';

export interface LoginCommand {
  phone: string;
  password: string;
}

@Injectable()
export class LoginUseCase {
  private dummyHash: Promise<string> | undefined;

  constructor(
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    @Inject(PASSWORD_HASHER) private readonly hasher: PasswordHasher,
    private readonly tokens: TokenIssuer,
  ) {}

  async execute(command: LoginCommand): Promise<TokenPair> {
    const account = await this.accounts.findByPhone(PhoneNumber.parse(command.phone));
    // Always verify against some hash so unknown numbers take as long as wrong passwords.
    const hash = account?.passwordHash ?? (await this.timingDummyHash());
    const valid = await this.hasher.verify(hash, command.password);
    if (!account?.passwordHash || !valid) {
      throw new DomainError(
        'INVALID_CREDENTIALS',
        'Invalid phone number or password',
        'unauthorized',
      );
    }
    return this.tokens.issue(account.id);
  }

  private timingDummyHash(): Promise<string> {
    this.dummyHash ??= this.hasher.hash('sunbula-timing-equalizer');
    return this.dummyHash;
  }
}
