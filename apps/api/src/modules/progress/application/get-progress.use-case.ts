import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { PaperHistoryReader } from '../../paper-history';
import { MUSHAF_INDEX, type MushafIndex } from '../../quran';
import { RecitationReader } from '../../recitation';
import {
  calculateProgress,
  memorizedWordCount,
  type Progress,
} from '../domain/progress-calculator';

export interface StudentProgress extends Progress {
  /** Memorized words per source, each source's own overlaps counted once. */
  sources: { app: number; paper: number };
}

/**
 * The student's memorization progress from passing recitations (every grade but REPEAT) and
 * active paper-history entries, for anyone AccessPolicy.assertCanViewStudent lets through
 * (404 STUDENT_NOT_FOUND, 403 NOT_ALLOWED). A viewer with the current view counts every record;
 * a former mosque's manager only the records made in a mosque they may see (canViewRecord).
 */
@Injectable()
export class GetProgressUseCase {
  constructor(
    private readonly access: AccessPolicy,
    private readonly recitations: RecitationReader,
    private readonly paperHistory: PaperHistoryReader,
    @Inject(MUSHAF_INDEX) private readonly mushaf: MushafIndex,
  ) {}

  async execute(actor: Actor, studentId: string): Promise<StudentProgress> {
    const scope = await this.access.studentViewScope(actor, studentId);
    const filter =
      scope === 'current' ? {} : { mosqueIds: await this.visibleMosques(actor, studentId) };
    const app = await this.recitations.passingRanges(studentId, filter);
    const paper = await this.paperHistory.activeRanges(studentId, filter);
    return {
      ...calculateProgress([...app, ...paper], this.mushaf),
      sources: {
        app: memorizedWordCount(app, this.mushaf),
        paper: memorizedWordCount(paper, this.mushaf),
      },
    };
  }

  /** The mosques the student's records were made in whose records the actor may see. */
  private async visibleMosques(actor: Actor, studentId: string): Promise<string[]> {
    const candidates = new Set([
      ...(await this.recitations.mosqueIdsOfStudent(studentId)),
      ...(await this.paperHistory.mosqueIdsOfStudent(studentId)),
    ]);
    const visible: string[] = [];
    for (const mosqueId of candidates) {
      if (await this.access.canViewRecord(actor, { studentId, mosqueId })) visible.push(mosqueId);
    }
    return visible;
  }
}
