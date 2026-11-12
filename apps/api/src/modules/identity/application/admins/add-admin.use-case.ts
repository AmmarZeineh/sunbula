import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../../shared/application/access-policy';
import type { Actor } from '../../../../shared/application/actor';
import { PhoneNumber } from '../../../../shared/domain/phone-number';
import { normalizePersonName } from '../../domain/account';
import { ACCOUNT_REPOSITORY, type AccountRepository } from '../account.repository.port';
import { IssueInviteService, type IssuedInvite } from '../issue-invite.service';
import { adminView, alreadyAdmin, type AdminView } from './admin-view';

export interface AddAdminCommand {
  phone: string;
  fullName: string;
}

export interface AddedAdmin {
  admin: AdminView;
  /** Only for an account without a password; an existing user signs in as before. */
  invite?: IssuedInvite;
}

/**
 * Makes the account for the phone a platform admin, creating it if needed. Its other roles
 * (teacher, parent, ...) are kept. The name is written only when the account has none.
 */
@Injectable()
export class AddAdminUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    private readonly invites: IssueInviteService,
  ) {}

  async execute(actor: Actor, command: AddAdminCommand): Promise<AddedAdmin> {
    await this.access.assertPlatformAdmin(actor);
    const fullName = normalizePersonName(command.fullName);
    return this.add(actor, PhoneNumber.parse(command.phone), fullName);
  }

  @Transactional()
  private async add(actor: Actor, phone: PhoneNumber, fullName: string): Promise<AddedAdmin> {
    await this.accounts.upsertByPhone(phone);
    const account = await this.accounts.findByPhoneForUpdate(phone);
    if (!account) throw new Error(`Account for ${phone.e164} vanished after upsert`);
    if (account.isPlatformAdmin) throw alreadyAdmin();
    if (account.fullName === null) account.rename(fullName);
    account.promoteToPlatformAdmin();
    await this.accounts.save(account);
    if (account.passwordHash !== null) return { admin: adminView(account) };
    const invite = await this.invites.issue(account.id, actor.accountId, 'ADMIN');
    return { admin: adminView(account), invite };
  }
}
