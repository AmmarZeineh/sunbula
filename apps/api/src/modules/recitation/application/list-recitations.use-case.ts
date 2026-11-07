import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { MUSHAF_INDEX, type MushafIndex } from '../../quran';
import { RecitationCursor } from './recitation-cursor';
import { RECITATION_REPOSITORY, type RecitationRepository } from './recitation.repository.port';
import { type RecitationView, viewOf } from './recitation-view';

export interface RecitationPage {
  items: RecitationView[];
  /** Null on the last page. */
  nextCursor: string | null;
}

/**
 * A page of the student's recitations, newest first by (recordedAt, id), as far as the actor
 * may see them: anyone AccessPolicy.assertCanViewStudent lets through (404 STUDENT_NOT_FOUND,
 * 403 NOT_ALLOWED), then canViewRecord per mosque the recitations were made in, applied in the
 * query so every page is full. 400 INVALID_CURSOR for an unreadable cursor.
 */
@Injectable()
export class ListRecitationsUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(RECITATION_REPOSITORY) private readonly recitations: RecitationRepository,
    @Inject(MUSHAF_INDEX) private readonly mushaf: MushafIndex,
  ) {}

  async execute(
    actor: Actor,
    studentId: string,
    page: { cursor?: string; limit: number },
  ): Promise<RecitationPage> {
    await this.access.assertCanViewStudent(actor, studentId);
    const after = page.cursor === undefined ? null : RecitationCursor.decode(page.cursor);
    const mosqueIds: string[] = [];
    for (const mosqueId of await this.recitations.mosqueIdsOfStudent(studentId)) {
      if (await this.access.canViewRecord(actor, { studentId, mosqueId })) mosqueIds.push(mosqueId);
    }
    if (mosqueIds.length === 0) return { items: [], nextCursor: null };
    // One extra row tells whether another page follows.
    const rows = await this.recitations.listByStudent(studentId, {
      mosqueIds,
      after,
      limit: page.limit + 1,
    });
    const items = rows.slice(0, page.limit);
    const last = items.at(-1);
    return {
      items: items.map((recitation) => viewOf(this.mushaf, recitation)),
      nextCursor:
        rows.length > page.limit && last !== undefined
          ? RecitationCursor.encode({ recordedAt: last.recordedAt, id: last.id })
          : null,
    };
  }
}
