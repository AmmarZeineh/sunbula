import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { MUSHAF_INDEX, type MushafIndex } from '../../quran';
import {
  STUDENT_REPOSITORY,
  type StudentRepository,
  loadStudentForTeachingWrite,
} from '../../students';
import { PaperHistoryEntry } from '../domain/paper-history-entry';
import { type PaperHistoryItem, parsePaperHistoryItems } from '../domain/paper-history-item';
import {
  PAPER_HISTORY_REPOSITORY,
  type PaperHistoryRepository,
} from './paper-history.repository.port';

/**
 * The circle's teacher or the mosque's manager copies an active student's paper sheet. Runs
 * under the student's row lock, so retries and concurrent requests see each other's entries:
 * an item that already has an active entry adds nothing. Returns the active entry of every
 * distinct requested item, in request order.
 */
@Injectable()
export class RecordPaperHistoryUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(PAPER_HISTORY_REPOSITORY) private readonly entries: PaperHistoryRepository,
    @Inject(MUSHAF_INDEX) private readonly mushaf: MushafIndex,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(
    actor: Actor,
    studentId: string,
    raw: readonly PaperHistoryItem[],
  ): Promise<PaperHistoryEntry[]> {
    const student = await loadStudentForTeachingWrite(this.access, this.students, actor, studentId);
    student.assertActive();
    const items = parsePaperHistoryItems(this.mushaf, raw);
    const active = await this.entries.listActiveByStudent(student.id);
    const result: PaperHistoryEntry[] = [];
    for (const item of items) {
      const existing = active.find((entry) => entry.matches(item));
      if (existing) {
        result.push(existing);
        continue;
      }
      const entry = PaperHistoryEntry.record(
        {
          studentId: student.id,
          mosqueId: student.currentMosqueId,
          item,
          enteredBy: actor.accountId,
        },
        this.clock,
      );
      await this.entries.save(entry);
      result.push(entry);
    }
    return result;
  }
}
