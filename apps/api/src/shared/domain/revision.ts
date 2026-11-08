import type { Clock } from './clock';
import { newId } from './ids';

/**
 * The kinds of records whose changes are kept: corrections of recitations and attendance, and
 * reactivations of students (their status and circle).
 */
export type RevisionEntityType = 'RECITATION' | 'ATTENDANCE' | 'STUDENT';

export type JsonValue =
  string | number | boolean | null | JsonValue[] | { [key: string]: JsonValue };

/** The changed fields of a record, before or after the edit. */
export type RevisionSnapshot = { [key: string]: JsonValue };

/** One change of a record: who made it, when, and what it was before and after. */
export interface Revision {
  readonly id: string;
  readonly entityType: RevisionEntityType;
  readonly entityId: string;
  readonly editedBy: string;
  readonly editedAt: Date;
  readonly before: RevisionSnapshot;
  readonly after: RevisionSnapshot;
}

export function recordRevision(input: Omit<Revision, 'id' | 'editedAt'>, clock: Clock): Revision {
  return { id: newId(), ...input, editedAt: clock.now() };
}
