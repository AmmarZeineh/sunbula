import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import type { PaperHistoryEntry } from '../domain/paper-history-entry';
import {
  PAPER_HISTORY_REPOSITORY,
  type PaperHistoryRepository,
} from './paper-history.repository.port';

/**
 * The student's paper history, revoked entries included, as far as the actor may see it:
 * anyone AccessPolicy.assertCanViewStudent lets through, then each entry by canViewRecord (a
 * former mosque's manager sees only the entries made in that mosque).
 */
@Injectable()
export class ListPaperHistoryUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(PAPER_HISTORY_REPOSITORY) private readonly entries: PaperHistoryRepository,
  ) {}

  async execute(actor: Actor, studentId: string): Promise<PaperHistoryEntry[]> {
    await this.access.assertCanViewStudent(actor, studentId);
    const all = await this.entries.listByStudent(studentId);
    const visibleMosques = new Set<string>();
    for (const mosqueId of new Set(all.map((entry) => entry.mosqueId))) {
      if (await this.access.canViewRecord(actor, { studentId, mosqueId })) {
        visibleMosques.add(mosqueId);
      }
    }
    return all.filter((entry) => visibleMosques.has(entry.mosqueId));
  }
}
