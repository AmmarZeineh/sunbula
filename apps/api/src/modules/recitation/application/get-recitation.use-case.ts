import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { MUSHAF_INDEX, type MushafIndex } from '../../quran';
import { recitationNotFound, recitationNotVisible } from '../domain/errors';
import { RECITATION_REPOSITORY, type RecitationRepository } from './recitation.repository.port';
import { type RecitationView, viewOf } from './recitation-view';

/**
 * One recitation for whoever AccessPolicy.canViewRecord lets see it (a former mosque's manager
 * only the ones made in that mosque): 404 RECITATION_NOT_FOUND, 403 NOT_ALLOWED.
 */
@Injectable()
export class GetRecitationUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(RECITATION_REPOSITORY) private readonly recitations: RecitationRepository,
    @Inject(MUSHAF_INDEX) private readonly mushaf: MushafIndex,
  ) {}

  async execute(actor: Actor, recitationId: string): Promise<RecitationView> {
    const recitation = await this.recitations.findById(recitationId);
    if (!recitation) throw recitationNotFound();
    const visible = await this.access.canViewRecord(actor, {
      studentId: recitation.studentId,
      mosqueId: recitation.mosqueId,
    });
    if (!visible) throw recitationNotVisible();
    return viewOf(this.mushaf, recitation);
  }
}
