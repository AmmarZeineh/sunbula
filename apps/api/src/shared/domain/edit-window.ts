import type { Clock } from './clock';
import { DomainError } from './domain-error';

/** How long the recorder may correct their own recitation or attendance record. */
export const EDIT_WINDOW_HOURS = 24;
const EDIT_WINDOW_MS = EDIT_WINDOW_HOURS * 3_600_000;

/** What the correction rule needs to know about a record. */
export interface EditableRecord {
  recordedBy: string;
  recordedAt: Date;
  /** The mosque the record was made in; the caller asks whether the actor manages it. */
  mosqueId: string;
}

function editWindowClosed(): DomainError {
  return new DomainError(
    'EDIT_WINDOW_CLOSED',
    `Records can be corrected by their recorder for ${EDIT_WINDOW_HOURS} hours only`,
    'forbidden',
  );
}

function notAllowed(): DomainError {
  return new DomainError('NOT_ALLOWED', 'You are not allowed to do this', 'forbidden');
}

/**
 * Who may correct a recitation or attendance record: the manager of the record's mosque at any
 * time; the recorder until 24 hours after recordedAt (exactly 24 hours still passes); nobody
 * else. Shared by attendance and recitation.
 */
export const EditWindow = {
  assertCanEdit(
    actor: { accountId: string },
    record: EditableRecord,
    isManagerOfMosque: boolean,
    clock: Clock,
  ): void {
    EditWindow.assertCanEditAt(actor, record, isManagerOfMosque, clock.now());
  },

  /**
   * The same rule for a correction made at `editedAt` and sent later (the offline queue): the
   * window runs from the record's recordedAt to the correction's own time, not its arrival.
   */
  assertCanEditAt(
    actor: { accountId: string },
    record: EditableRecord,
    isManagerOfMosque: boolean,
    editedAt: Date,
  ): void {
    if (isManagerOfMosque) return;
    if (actor.accountId !== record.recordedBy) throw notAllowed();
    if (editedAt.getTime() > record.recordedAt.getTime() + EDIT_WINDOW_MS) {
      throw editWindowClosed();
    }
  },
};
