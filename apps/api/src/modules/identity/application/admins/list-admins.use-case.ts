import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../../shared/application/access-policy';
import type { Actor } from '../../../../shared/application/actor';
import { ACCOUNT_REPOSITORY, type AccountRepository } from '../account.repository.port';
import { adminView, type AdminView } from './admin-view';

/** Every platform admin: the owner admin first, then by name (unnamed last), then by phone. */
@Injectable()
export class ListAdminsUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
  ) {}

  async execute(actor: Actor): Promise<AdminView[]> {
    await this.access.assertPlatformAdmin(actor);
    const admins = (await this.accounts.listPlatformAdmins()).map(adminView);
    return admins.sort(
      (a, b) =>
        Number(b.isOwner) - Number(a.isOwner) ||
        Number(a.fullName === null) - Number(b.fullName === null) ||
        (a.fullName ?? '').localeCompare(b.fullName ?? '', 'ar') ||
        a.phone.localeCompare(b.phone),
    );
  }
}
