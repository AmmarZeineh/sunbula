import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import type { Mosque } from '../domain/mosque';
import { loadMosque } from './load-mosque';
import { MOSQUE_REPOSITORY, type MosqueRepository } from './mosque.repository.port';

@Injectable()
export class RenameMosqueUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(MOSQUE_REPOSITORY) private readonly mosques: MosqueRepository,
  ) {}

  @Transactional()
  async execute(actor: Actor, mosqueId: string, name: string): Promise<Mosque> {
    await this.access.assertPlatformAdmin(actor);
    const mosque = await loadMosque(this.mosques, mosqueId);
    mosque.rename(name);
    await this.mosques.save(mosque);
    return mosque;
  }
}
