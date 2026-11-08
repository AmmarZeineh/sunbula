import type { PaperHistoryRepository } from '../../src/modules/paper-history/application/paper-history.repository.port';
import {
  PaperHistoryEntry,
  type PaperHistoryEntryProps,
} from '../../src/modules/paper-history/domain/paper-history-entry';

/**
 * In-memory PaperHistoryRepository storing rows like the database, including the partial
 * unique index on active (studentId, kind, number).
 */
export class InMemoryPaperHistory implements PaperHistoryRepository {
  readonly rows = new Map<string, PaperHistoryEntryProps>();

  async findById(id: string): Promise<PaperHistoryEntry | null> {
    const row = this.rows.get(id);
    return row ? PaperHistoryEntry.restore(row) : null;
  }
  async listByStudent(studentId: string): Promise<PaperHistoryEntry[]> {
    return this.of(studentId).map((row) => PaperHistoryEntry.restore(row));
  }
  async listActiveByStudent(studentId: string): Promise<PaperHistoryEntry[]> {
    return this.of(studentId)
      .filter((row) => row.revokedAt === null)
      .map((row) => PaperHistoryEntry.restore(row));
  }
  async save(entry: PaperHistoryEntry): Promise<void> {
    const row = entry.toProps();
    const clash = this.of(row.studentId).find(
      (other) =>
        other.id !== row.id &&
        other.revokedAt === null &&
        other.kind === row.kind &&
        other.number === row.number,
    );
    if (row.revokedAt === null && clash) {
      throw new Error('unique violation: PaperHistoryEntry_studentId_kind_number_active_key');
    }
    this.rows.set(row.id, row);
  }

  private of(studentId: string): PaperHistoryEntryProps[] {
    return [...this.rows.values()]
      .filter((row) => row.studentId === studentId)
      .sort((a, b) => a.enteredAt.getTime() - b.enteredAt.getTime() || a.id.localeCompare(b.id));
  }
}
