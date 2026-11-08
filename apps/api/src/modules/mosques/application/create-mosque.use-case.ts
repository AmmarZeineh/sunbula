import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { Mosque } from '../domain/mosque';
import { AccountByPhoneResolver, AccountProfiles } from '../../identity';
import { MOSQUE_REPOSITORY, type MosqueRepository } from './mosque.repository.port';
import type { MosqueWithInvite } from './mosque-with-invite';

export interface CreateMosqueCommand {
  name: string;
  managerPhone: string;
  managerName: string;
}

/** Platform admin adds a mosque with its manager's phone number. */
@Injectable()
export class CreateMosqueUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(MOSQUE_REPOSITORY) private readonly mosques: MosqueRepository,
    private readonly managers: AccountByPhoneResolver,
    private readonly profiles: AccountProfiles,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(actor: Actor, command: CreateMosqueCommand): Promise<MosqueWithInvite> {
    await this.access.assertPlatformAdmin(actor);
    const manager = await this.managers.resolve(
      { phone: PhoneNumber.parse(command.managerPhone), name: command.managerName },
      actor.accountId,
    );
    const mosque = Mosque.create(command.name, manager.accountId, this.clock);
    await this.mosques.save(mosque);
    const profile = await this.profiles.byId(manager.accountId);
    return manager.invite
      ? { mosque, manager: profile, invite: manager.invite }
      : { mosque, manager: profile };
  }
}
