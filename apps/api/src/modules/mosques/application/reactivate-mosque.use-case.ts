import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { AccountProfiles } from '../../identity';
import { loadMosqueForUpdate } from './load-mosque';
import type { ManagedMosque } from './mosque-with-invite';
import { MOSQUE_REPOSITORY, type MosqueRepository } from './mosque.repository.port';

/** Under the mosque's row lock, like every admin edit of a mosque. */
@Injectable()
export class ReactivateMosqueUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(MOSQUE_REPOSITORY) private readonly mosques: MosqueRepository,
    private readonly profiles: AccountProfiles,
  ) {}

  @Transactional()
  async execute(actor: Actor, mosqueId: string): Promise<ManagedMosque> {
    await this.access.assertPlatformAdmin(actor);
    const mosque = await loadMosqueForUpdate(this.mosques, mosqueId);
    mosque.reactivate();
    await this.mosques.save(mosque);
    return { mosque, manager: await this.profiles.byId(mosque.managerAccountId) };
  }
}
