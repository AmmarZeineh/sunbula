import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { AccountProfiles } from '../../identity';
import { loadMosqueForUpdate } from './load-mosque';
import type { ManagedMosque } from './mosque-with-invite';
import { MOSQUE_REPOSITORY, type MosqueRepository } from './mosque.repository.port';

/**
 * No data is deleted: the mosque's roles disappear and its scoped writes are refused. Under the
 * mosque's row lock, so a concurrent rename cannot write the old status back.
 */
@Injectable()
export class DeactivateMosqueUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(MOSQUE_REPOSITORY) private readonly mosques: MosqueRepository,
    private readonly profiles: AccountProfiles,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(actor: Actor, mosqueId: string): Promise<ManagedMosque> {
    await this.access.assertPlatformAdmin(actor);
    const mosque = await loadMosqueForUpdate(this.mosques, mosqueId);
    mosque.deactivate(this.clock);
    await this.mosques.save(mosque);
    return { mosque, manager: await this.profiles.byId(mosque.managerAccountId) };
  }
}
