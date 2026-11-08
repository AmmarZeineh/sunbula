import type { Clock } from '../../../shared/domain/clock';
import { newId } from '../../../shared/domain/ids';
import { type PaperHistoryItem, type PaperHistoryKind, sameItem } from './paper-history-item';

export interface PaperHistoryEntryProps {
  id: string;
  studentId: string;
  /** The student's mosque when the entry was made (what canViewRecord scopes by). */
  mosqueId: string;
  kind: PaperHistoryKind;
  number: number;
  /** The teacher or manager who entered it. */
  enteredBy: string;
  enteredAt: Date;
  revokedAt: Date | null;
  revokedBy: string | null;
}

/**
 * One juz or surah from the student's paper sheet. Revoking (a mistaken entry) keeps the row
 * for the history; a revoked entry no longer counts as memorized. Never deleted.
 */
export class PaperHistoryEntry {
  private constructor(private props: PaperHistoryEntryProps) {}

  static record(
    input: { studentId: string; mosqueId: string; item: PaperHistoryItem; enteredBy: string },
    clock: Clock,
  ): PaperHistoryEntry {
    return new PaperHistoryEntry({
      id: newId(),
      studentId: input.studentId,
      mosqueId: input.mosqueId,
      kind: input.item.kind,
      number: input.item.number,
      enteredBy: input.enteredBy,
      enteredAt: clock.now(),
      revokedAt: null,
      revokedBy: null,
    });
  }

  static restore(props: PaperHistoryEntryProps): PaperHistoryEntry {
    return new PaperHistoryEntry({ ...props });
  }

  get id(): string {
    return this.props.id;
  }
  get studentId(): string {
    return this.props.studentId;
  }
  get mosqueId(): string {
    return this.props.mosqueId;
  }
  get item(): PaperHistoryItem {
    return { kind: this.props.kind, number: this.props.number };
  }
  get isActive(): boolean {
    return this.props.revokedAt === null;
  }

  matches(item: PaperHistoryItem): boolean {
    return sameItem(this.item, item);
  }

  /** Idempotent: a second revoke keeps the first one's time and author. */
  revoke(by: string, clock: Clock): void {
    if (!this.isActive) return;
    this.props.revokedAt = clock.now();
    this.props.revokedBy = by;
  }

  toProps(): PaperHistoryEntryProps {
    return { ...this.props };
  }
}
