import type { Clock } from './clock';
import { newId } from './ids';

/** The kinds of records whose corrections are kept (attendance now, recitation in Task 15). */
export type RevisionEntityType = 'RECITATION' | 'ATTENDANCE';

export type JsonValue =
  string | number | boolean | null | JsonValue[] | { [key: string]: JsonValue };

/** The corrected fields of a record, before or after the edit. */
export type RevisionSnapshot = { [key: string]: JsonValue };

/** One correction of a record: who changed it, when, and what it was before and after. */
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
