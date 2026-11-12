import { DomainError } from '../../../shared/domain/domain-error';

export function recitationNotFound(): DomainError {
  return new DomainError('RECITATION_NOT_FOUND', 'Recitation not found', 'not_found');
}

/** Known recitation the actor may not see (AccessPolicy.canViewRecord). */
export function recitationNotVisible(): DomainError {
  return new DomainError('NOT_ALLOWED', 'You are not allowed to do this', 'forbidden');
}

/** A mistake on a word outside the recited range. */
export function mistakeOutsideRange(): DomainError {
  return new DomainError(
    'MISTAKE_OUTSIDE_RANGE',
    'A mistake lies outside the recited range',
    'validation',
  );
}

/** Two mistakes on one word (a word carries at most one mistake). */
export function duplicateMistake(): DomainError {
  return new DomainError('DUPLICATE_MISTAKE', 'Two mistakes on the same word', 'validation');
}

export function noteTooLong(max: number): DomainError {
  return new DomainError(
    'NOTE_TOO_LONG',
    `The note may have ${max} characters at most`,
    'validation',
  );
}

export function tooManyMistakes(max: number): DomainError {
  return new DomainError(
    'TOO_MANY_MISTAKES',
    `A recitation may have ${max} mistakes at most`,
    'validation',
  );
}

/** The idempotency key already names a recitation of another student or with other content. */
export function idempotencyKeyReused(): DomainError {
  return new DomainError(
    'IDEMPOTENCY_KEY_REUSED',
    'This idempotency key was already used for a different recitation',
    'conflict',
  );
}

/** The given session is not one of the student's current circle (or does not exist). */
export function sessionNotInCircle(): DomainError {
  return new DomainError(
    'SESSION_NOT_IN_CIRCLE',
    "The session does not belong to the student's circle",
    'validation',
  );
}

/** A submission names its session both by id and by date. */
export function sessionRefConflict(): DomainError {
  return new DomainError(
    'SESSION_REF_CONFLICT',
    'Name the session by sessionId or by sessionDate, not both',
    'validation',
  );
}

/** A late recitation's student was in no circle at its recordedAt. */
export function studentNotInCircle(): DomainError {
  return new DomainError(
    'STUDENT_NOT_IN_CIRCLE',
    'The student was not in a circle when the recitation was recorded',
    'validation',
  );
}
