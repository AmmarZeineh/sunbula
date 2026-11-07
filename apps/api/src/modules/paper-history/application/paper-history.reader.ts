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

  /**
   * The ayah ranges of the student's active (not revoked) entries, in mushaf order; with
   * `filter.mosqueIds`, only the entries made in those mosques. Ranges may overlap.
   */
  async activeRanges(
    studentId: string,
    filter: { mosqueIds?: readonly string[] } = {},
  ): Promise<AyahRange[]> {
    const { mosqueIds } = filter;
    const entries = await this.entries.listActiveByStudent(studentId);
    return entries
      .filter((entry) => mosqueIds === undefined || mosqueIds.includes(entry.mosqueId))
      .map((entry) => rangeOfItem(this.mushaf, entry.item))
      .map((range) => ({ range, start: this.mushaf.globalIndex(range.from) }))
      .sort((a, b) => a.start - b.start)
      .map(({ range }) => range);
  }

  /** The distinct mosques the student's active entries were made in. */
  async mosqueIdsOfStudent(studentId: string): Promise<string[]> {
    const entries = await this.entries.listActiveByStudent(studentId);
    return [...new Set(entries.map((entry) => entry.mosqueId))];
  }
}
