import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { DomainError } from '../../../shared/domain/domain-error';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { Invite } from '../domain/invite';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './account.repository.port';
import { IDENTITY_SETTINGS, type IdentitySettings } from './identity-settings.port';
import { INVITE_REPOSITORY, type InviteRepository } from './invite.repository.port';

export interface IssuedInvite {
  code: string;
  expiresAt: Date;
  whatsappUrl: string;
  message: string;
}

/** A request that succeeded without handing out a code (see AccountByPhoneResolver). */
export interface WithheldInvite {
  inviteWithheld: true;
}

export function inviteMessage(code: string, appDownloadUrl: string): string {
  return (
    'السلام عليكم، تمت دعوتك إلى تطبيق سنبلة لمتابعة حلقات تحفيظ القرآن الكريم.\n' +
    `رمز الدعوة: ${code}\n` +
    `حمّل التطبيق من: ${appDownloadUrl}\n` +
    'ثم افتح التطبيق وأدخل رقم هاتفك ورمز الدعوة.'
  );
}

/**
 * Issues a fresh invite code for an account, revoking any previous open invite.
 * The caller is responsible for authorization.
 */
@Injectable()
export class IssueInviteService {
  constructor(
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    @Inject(INVITE_REPOSITORY) private readonly invites: InviteRepository,
    @Inject(IDENTITY_SETTINGS) private readonly settings: IdentitySettings,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async issue(targetAccountId: string, issuedBy: string): Promise<IssuedInvite> {
    // Locked: a concurrent redeem or issue for this account waits for this one.
    const account = await this.accounts.findByIdForUpdate(targetAccountId);
    if (!account) throw new DomainError('ACCOUNT_NOT_FOUND', 'Account not found', 'not_found');

    await this.invites.revokeAllForAccount(account.id, this.clock.now());
    const { invite, plainCode } = Invite.issue(
      account.id,
      issuedBy,
      this.clock,
      this.settings.invitePepper,
    );
    await this.invites.save(invite);

    const message = inviteMessage(plainCode, this.settings.appDownloadUrl);
    const digits = PhoneNumber.parse(account.phone).toWhatsAppDigits();
    return {
      code: plainCode,
      expiresAt: invite.expiresAt,
      whatsappUrl: `https://wa.me/${digits}?text=${encodeURIComponent(message)}`,
      message,
    };
  }
}
