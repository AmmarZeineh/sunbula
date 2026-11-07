import type { PaperHistoryEntry } from '../domain/paper-history-entry';

export interface PaperHistoryRepository {
  findById(id: string): Promise<PaperHistoryEntry | null>;
  /** Every entry of the student, active and revoked, oldest first. */
  listByStudent(studentId: string): Promise<PaperHistoryEntry[]>;
  /** The student's entries that are not revoked, oldest first. */
  listActiveByStudent(studentId: string): Promise<PaperHistoryEntry[]>;
  /**
   * Inserts or updates the entry. A second active entry for the same (student, kind, number)
   * violates a partial unique index; callers lock the student and check first.
   */
  save(entry: PaperHistoryEntry): Promise<void>;
}

export const PAPER_HISTORY_REPOSITORY = Symbol('PAPER_HISTORY_REPOSITORY');
