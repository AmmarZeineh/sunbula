import type { AyahRange } from '../../quran';
import type { Recitation } from '../domain/recitation';

/** Where a page of the newest-first list continues: strictly older than this recitation. */
export interface RecitationPosition {
  recordedAt: Date;
  id: string;
}

/** Narrows a read to the records made in one of `mosqueIds`; all records when absent. */
export interface RecordMosqueFilter {
  mosqueIds?: readonly string[];
}

/** Thrown by insert when another recitation already holds the idempotency key. */
export class IdempotencyKeyTakenError extends Error {
  constructor(readonly idempotencyKey: string) {
    super(`Idempotency key ${idempotencyKey} is already used`);
    this.name = 'IdempotencyKeyTakenError';
  }
}

export interface RecitationRepository {
  /** The recitation with its mistakes. */
  findById(id: string): Promise<Recitation | null>;
  /**
   * Like findById, but locks the recitation row (SELECT ... FOR UPDATE) until the surrounding
   * transaction ends, so corrections of one recitation run one after another.
   */
  findByIdForUpdate(id: string): Promise<Recitation | null>;
  findByIdempotencyKey(idempotencyKey: string): Promise<Recitation | null>;
  /**
   * Inserts the recitation and its mistakes. Throws IdempotencyKeyTakenError when the key is
   * already taken (by a concurrent transaction that committed first); the surrounding
   * transaction is then aborted and must be rolled back.
   */
  insert(recitation: Recitation): Promise<void>;
  /** Writes a correction: range, grade, note and updatedAt, and replaces the mistakes. */
  update(recitation: Recitation): Promise<void>;
  /** The distinct mosques the student's recitations were made in. */
  mosqueIdsOfStudent(studentId: string): Promise<string[]>;
  /**
   * The student's recitations made in one of `mosqueIds`, newest first by (recordedAt, id),
   * strictly after `after` in that order when given, at most `limit`.
   */
  listByStudent(
    studentId: string,
    query: { mosqueIds: readonly string[]; after: RecitationPosition | null; limit: number },
  ): Promise<Recitation[]>;
  /**
   * The ranges of the student's recitations not graded REPEAT, in mushaf order (by start); only
   * those made in one of `filter.mosqueIds` when given.
   */
  passingRanges(studentId: string, filter?: RecordMosqueFilter): Promise<AyahRange[]>;
  /** When the student's latest recitation was recorded; null when there is none. */
  lastRecordedAt(studentId: string): Promise<Date | null>;
}

export const RECITATION_REPOSITORY = Symbol('RECITATION_REPOSITORY');
