import { Inject, Injectable } from '@nestjs/common';
import type { AyahRange } from '../../quran';
import {
  RECITATION_REPOSITORY,
  type RecordMosqueFilter,
  type RecitationRepository,
} from './recitation.repository.port';

/** What other modules (progress, dashboard) read of a student's recitations. No access check. */
@Injectable()
export class RecitationReader {
  constructor(@Inject(RECITATION_REPOSITORY) private readonly recitations: RecitationRepository) {}

  /**
   * The ranges of the recitations that count toward memorization (every grade but REPEAT), in
   * mushaf order; they may overlap, so consumers merge them. With `filter.mosqueIds`, only the
   * recitations made in those mosques.
   */
  passingRanges(studentId: string, filter: RecordMosqueFilter = {}): Promise<AyahRange[]> {
    return this.recitations.passingRanges(studentId, filter);
  }

  /** The distinct mosques the student's recitations were made in. */
  mosqueIdsOfStudent(studentId: string): Promise<string[]> {
    return this.recitations.mosqueIdsOfStudent(studentId);
  }

  /** When the student last recited; null when never. */
  lastRecitationAt(studentId: string): Promise<Date | null> {
    return this.recitations.lastRecordedAt(studentId);
  }
}
