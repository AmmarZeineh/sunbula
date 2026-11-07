import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { IssueInviteService, type IssuedInvite } from '../../identity';
import { loadMosque } from './load-mosque';
import { MOSQUE_REPOSITORY, type MosqueRepository } from './mosque.repository.port';

/** Reissues the current manager's invite (first login or lost access); older codes stop working. */
@Injectable()
export class IssueManagerInviteUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(MOSQUE_REPOSITORY) private readonly mosques: MosqueRepository,
    private readonly invites: IssueInviteService,
  ) {}

  @Transactional()
  async execute(actor: Actor, mosqueId: string): Promise<IssuedInvite> {
    await this.access.assertPlatformAdmin(actor);
    const mosque = await loadMosque(this.mosques, mosqueId);
    return this.invites.issue(mosque.managerAccountId, actor.accountId);
  }
}
