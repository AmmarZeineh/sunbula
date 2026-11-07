import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import type { Mosque } from '../domain/mosque';
import { MOSQUE_REPOSITORY, type MosqueRepository } from './mosque.repository.port';

@Injectable()
export class ListMosquesUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(MOSQUE_REPOSITORY) private readonly mosques: MosqueRepository,
  ) {}

  async execute(actor: Actor): Promise<Mosque[]> {
    await this.access.assertPlatformAdmin(actor);
    return this.mosques.list();
  }
}
