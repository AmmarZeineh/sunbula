import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { DomainError } from '../../../shared/domain/domain-error';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { assertPasswordPolicy } from '../domain/account';
import { InviteCode } from '../domain/invite-code';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './account.repository.port';
import { IDENTITY_SETTINGS, type IdentitySettings } from './identity-settings.port';
import { INVITE_REPOSITORY, type InviteRepository } from './invite.repository.port';
import { PASSWORD_HASHER, type PasswordHasher } from './password-hasher.port';
import {
  REFRESH_TOKEN_REPOSITORY,
  type RefreshTokenRepository,
} from './refresh-token.repository.port';
import { TokenIssuer, type TokenPair } from './token-issuer';

export interface RedeemInviteCommand {
  phone: string;
  code: string;
  password: string;
}

/**
 * First login (and password reset): phone + invite code + new password → tokens.
 * Unknown phone, no open invite and a wrong code all answer INVALID_INVITE, so the
 * response does not reveal which numbers have accounts.
 */
@Injectable()
export class RedeemInviteUseCase {
  constructor(
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    @Inject(INVITE_REPOSITORY) private readonly invites: InviteRepository,
    @Inject(REFRESH_TOKEN_REPOSITORY) private readonly refreshTokens: RefreshTokenRepository,
    @Inject(PASSWORD_HASHER) private readonly hasher: PasswordHasher,
    @Inject(IDENTITY_SETTINGS) private readonly settings: IdentitySettings,
    @Inject(CLOCK) private readonly clock: Clock,
    private readonly tokens: TokenIssuer,
  ) {}

  async execute(command: RedeemInviteCommand): Promise<TokenPair> {
    assertPasswordPolicy(command.password);
    const phone = PhoneNumber.parse(command.phone);
    const codeHash = InviteCode.hash(command.code, this.settings.invitePepper);
    const passwordHash = await this.hasher.hash(command.password);

    // A wrong code returns null instead of throwing, so the transaction commits the
    // failed attempt before the error is raised here.
    const tokens = await this.attempt(phone, codeHash, passwordHash);
    if (!tokens) {
      throw new DomainError(
        'INVALID_INVITE',
        'Invalid phone number or invite code',
        'unauthorized',
      );
    }
    return tokens;
  }

  @Transactional()
  private async attempt(
    phone: PhoneNumber,
    codeHash: string,
    passwordHash: string,
  ): Promise<TokenPair | null> {
    // Row lock serializes concurrent attempts on one account (attempt counter, single use).
    const account = await this.accounts.findByPhoneForUpdate(phone);
    if (!account) return null;

    // Only the presented code's own invite may reveal its state (used, revoked, ...).
    // Any other code is a failure against the account's open invite and always answers
    // INVALID_INVITE, so a guessed code never reveals whether that invite is locked or expired.
    const presented = await this.invites.findByCodeHash(codeHash);
    if (presented?.accountId !== account.id) {
      const open = await this.invites.findActiveByAccount(account.id);
      if (open) {
        open.registerFailure();
        await this.invites.save(open);
      }
      return null;
    }

    presented.redeem(codeHash, this.clock);

    account.setPasswordHash(passwordHash);
    await this.accounts.save(account);
    await this.invites.save(presented);
    await this.refreshTokens.revokeAllForAccount(account.id, this.clock.now());
    return this.tokens.issue(account.id);
  }
}
