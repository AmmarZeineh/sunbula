import { DomainError } from '../../../shared/domain/domain-error';

export function paperHistoryEntryNotFound(): DomainError {
  return new DomainError(
    'PAPER_HISTORY_ENTRY_NOT_FOUND',
    'Paper history entry not found',
    'not_found',
  );
}

/** Only entries made in the student's current mosque may be revoked, not pre-transfer ones. */
export function entryOfAnotherMosque(): DomainError {
  return new DomainError('NOT_ALLOWED', 'The entry was recorded in another mosque', 'forbidden');
}
