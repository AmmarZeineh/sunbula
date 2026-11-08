import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import {
  STUDENT_REPOSITORY,
  type StudentRepository,
  loadStudentForTeachingWrite,
} from '../../students';
import { entryOfAnotherMosque, paperHistoryEntryNotFound } from '../domain/errors';
import type { PaperHistoryEntry } from '../domain/paper-history-entry';
import {
  PAPER_HISTORY_REPOSITORY,
  type PaperHistoryRepository,
} from './paper-history.repository.port';

/**
 * The teacher of the student's current circle or the manager of its mosque withdraws a
 * mistaken entry of an active student. Only entries made in the student's current mosque
 * (403 NOT_ALLOWED for ones from before a transfer). Idempotent: revoking a revoked entry
 * returns it unchanged.
 */
@Injectable()
export class RevokePaperHistoryEntryUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(PAPER_HISTORY_REPOSITORY) private readonly entries: PaperHistoryRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(actor: Actor, entryId: string): Promise<PaperHistoryEntry> {
    const found = await this.entries.findById(entryId);
    if (!found) throw paperHistoryEntryNotFound();
    const student = await loadStudentForTeachingWrite(
      this.access,
      this.students,
      actor,
      found.studentId,
    );
    student.assertActive();
    // Entry writes all run under the student lock: re-read for the state the last writer left.
    const entry = (await this.entries.findById(entryId)) ?? found;
    if (entry.mosqueId !== student.currentMosqueId) throw entryOfAnotherMosque();
    if (entry.isActive) {
      entry.revoke(actor.accountId, this.clock);
      await this.entries.save(entry);
    }
    return entry;
  }
}
