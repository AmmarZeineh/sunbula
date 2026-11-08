import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { AccountByPhoneResolver, AccountProfiles } from '../../identity';
import { loadMosqueForUpdate } from './load-mosque';
import { MOSQUE_REPOSITORY, type MosqueRepository } from './mosque.repository.port';
import type { MosqueWithInvite } from './mosque-with-invite';

export interface ReplaceManagerCommand {
  managerPhone: string;
  managerName: string;
}

/**
 * Moves the MANAGER role to another phone number; the old manager's account stays. Locks the
 * mosque row before the new manager's account (lock order: mosque, then account).
 */
@Injectable()
export class ReplaceManagerUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(MOSQUE_REPOSITORY) private readonly mosques: MosqueRepository,
    private readonly managers: AccountByPhoneResolver,
    private readonly profiles: AccountProfiles,
  ) {}

  @Transactional()
  async execute(
    actor: Actor,
    mosqueId: string,
    command: ReplaceManagerCommand,
  ): Promise<MosqueWithInvite> {
    await this.access.assertPlatformAdmin(actor);
    const phone = PhoneNumber.parse(command.managerPhone);
    const mosque = await loadMosqueForUpdate(this.mosques, mosqueId);
    const manager = await this.managers.resolve(
      { phone, name: command.managerName },
      actor.accountId,
    );
    mosque.assignManager(manager.accountId);
    await this.mosques.save(mosque);
    const profile = await this.profiles.byId(manager.accountId);
    return manager.invite
      ? { mosque, manager: profile, invite: manager.invite }
      : { mosque, manager: profile };
  }
}
