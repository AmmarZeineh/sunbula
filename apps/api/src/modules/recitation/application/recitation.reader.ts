import { Inject, Injectable } from '@nestjs/common';
import type { AyahRange } from '../../quran';
import { RECITATION_REPOSITORY, type RecitationRepository } from './recitation.repository.port';

/** What other modules (progress, dashboard) read of a student's recitations. No access check. */
@Injectable()
export class RecitationReader {
  constructor(@Inject(RECITATION_REPOSITORY) private readonly recitations: RecitationRepository) {}

  /**
   * The ranges of the recitations that count toward memorization (every grade but REPEAT), in
   * mushaf order; they may overlap, so consumers merge them.
   */
  passingRanges(studentId: string): Promise<AyahRange[]> {
    return this.recitations.passingRanges(studentId);
  }

  /** When the student last recited; null when never. */
  lastRecitationAt(studentId: string): Promise<Date | null> {
    return this.recitations.lastRecordedAt(studentId);
  }
}
