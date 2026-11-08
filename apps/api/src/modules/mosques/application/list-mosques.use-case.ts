import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { AccountProfiles } from '../../identity';
import type { ManagedMosque } from './mosque-with-invite';
import { MOSQUE_REPOSITORY, type MosqueRepository } from './mosque.repository.port';

@Injectable()
export class ListMosquesUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(MOSQUE_REPOSITORY) private readonly mosques: MosqueRepository,
    private readonly profiles: AccountProfiles,
  ) {}

  async execute(actor: Actor): Promise<ManagedMosque[]> {
    await this.access.assertPlatformAdmin(actor);
    const mosques = await this.mosques.list();
    const withManagers = await this.profiles.attach(mosques, (m) => m.managerAccountId);
    return withManagers.map(([mosque, manager]) => ({ mosque, manager }));
  }
}
