import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import type { Mosque } from '../domain/mosque';
import { loadMosque } from './load-mosque';
import { MOSQUE_REPOSITORY, type MosqueRepository } from './mosque.repository.port';

/** No data is deleted: the mosque's roles disappear and its scoped writes are refused. */
@Injectable()
export class DeactivateMosqueUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(MOSQUE_REPOSITORY) private readonly mosques: MosqueRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(actor: Actor, mosqueId: string): Promise<Mosque> {
    await this.access.assertPlatformAdmin(actor);
    const mosque = await loadMosque(this.mosques, mosqueId);
    mosque.deactivate(this.clock);
    await this.mosques.save(mosque);
    return mosque;
  }
}
