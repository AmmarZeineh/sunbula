import { Inject, Injectable } from '@nestjs/common';
import { type AyahRange, MUSHAF_INDEX, type MushafIndex } from '../../quran';
import { rangeOfItem } from '../domain/paper-history-item';
import {
  PAPER_HISTORY_REPOSITORY,
  type PaperHistoryRepository,
} from './paper-history.repository.port';

/** What other modules (progress) read of a student's paper history. No access check. */
@Injectable()
export class PaperHistoryReader {
  constructor(
    @Inject(PAPER_HISTORY_REPOSITORY) private readonly entries: PaperHistoryRepository,
    @Inject(MUSHAF_INDEX) private readonly mushaf: MushafIndex,
  ) {}

  /** The ayah ranges of the student's active (not revoked) entries, in mushaf order. */
  async activeRanges(studentId: string): Promise<AyahRange[]> {
    const entries = await this.entries.listActiveByStudent(studentId);
    return entries
      .map((entry) => rangeOfItem(this.mushaf, entry.item))
      .map((range) => ({ range, start: this.mushaf.globalIndex(range.from) }))
      .sort((a, b) => a.start - b.start)
      .map(({ range }) => range);
  }
}
