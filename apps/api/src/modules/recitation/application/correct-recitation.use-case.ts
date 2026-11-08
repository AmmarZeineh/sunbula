import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import {
  REVISION_REPOSITORY,
  type RevisionRepository,
} from '../../../shared/application/revision.repository.port';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { EditWindow } from '../../../shared/domain/edit-window';
import { recordRevision } from '../../../shared/domain/revision';
import { MUSHAF_INDEX, type MushafIndex } from '../../quran';
import { recitationNotFound } from '../domain/errors';
import type { RecitationContentInput } from '../domain/recitation';
import { RECITATION_REPOSITORY, type RecitationRepository } from './recitation.repository.port';
import { type RecitationView, viewOf } from './recitation-view';

/**
 * Replaces a recitation's range, grade, note and mistakes, validated like a new one. EditWindow
 * decides who: its recorder within 24 hours of recordedAt, the manager of the recitation's
 * mosque at any time (403 EDIT_WINDOW_CLOSED / NOT_ALLOWED); then 409 MOSQUE_DEACTIVATED. This
 * holds even after the student left the mosque: it stays that mosque's record. Writes a
 * Revision (before and after) and notifies no one. The same content again changes nothing (no
 * revision). Runs under the recitation's row lock.
 */
@Injectable()
export class CorrectRecitationUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(RECITATION_REPOSITORY) private readonly recitations: RecitationRepository,
    @Inject(REVISION_REPOSITORY) private readonly revisions: RevisionRepository,
    @Inject(MUSHAF_INDEX) private readonly mushaf: MushafIndex,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(
    actor: Actor,
    recitationId: string,
    input: RecitationContentInput,
  ): Promise<RecitationView> {
    const recitation = await this.recitations.findByIdForUpdate(recitationId);
    if (!recitation) throw recitationNotFound();
    EditWindow.assertCanEdit(
      actor,
      recitation.editable,
      await this.access.isManagerOf(actor, recitation.mosqueId),
      this.clock,
    );
    await this.access.assertMosqueWritable(recitation.mosqueId);
    const change = recitation.correct(input, this.mushaf, this.clock);
    if (change) {
      await this.recitations.update(recitation);
      await this.revisions.add(
        recordRevision(
          {
            entityType: 'RECITATION',
            entityId: recitation.id,
            editedBy: actor.accountId,
            before: change.before,
            after: change.after,
          },
          this.clock,
        ),
      );
    }
    return viewOf(this.mushaf, recitation);
  }
}
