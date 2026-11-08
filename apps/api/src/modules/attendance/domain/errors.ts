import { DomainError } from '../../../shared/domain/domain-error';

export function sessionNotFound(): DomainError {
  return new DomainError('SESSION_NOT_FOUND', 'Session not found', 'not_found');
}

/** Sessions may be opened for today and the 7 days before it (Asia/Damascus). */
export function sessionDateOutOfRange(): DomainError {
  return new DomainError(
    'SESSION_DATE_OUT_OF_RANGE',
    'Sessions can be opened for today and the previous 7 days only',
    'validation',
  );
}

/** The student was not enrolled in the session's circle on the session's date. */
export function studentNotInCircle(): DomainError {
  return new DomainError(
    'STUDENT_NOT_IN_CIRCLE',
    'The student was not in this circle on the session date',
    'validation',
  );
}

/** A new attendance record for a deactivated student (same code as the students module). */
export function studentInactive(): DomainError {
  return new DomainError('STUDENT_INACTIVE', 'The student is deactivated', 'conflict');
}

/** A session list must start on or before its end and span at most `maxDays` days. */
export function invalidDateRange(maxDays: number): DomainError {
  return new DomainError(
    'INVALID_DATE_RANGE',
    `The range must start on or before its end and span at most ${maxDays} days`,
    'validation',
  );
}

/** An offline write's clientRecordId was already applied to another student's record. */
export function clientRecordIdReused(): DomainError {
  return new DomainError(
    'IDEMPOTENCY_KEY_REUSED',
    'This clientRecordId was already used for another attendance record',
    'conflict',
  );
}
