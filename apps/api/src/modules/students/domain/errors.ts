import { DomainError } from '../../../shared/domain/domain-error';

/** Any change to a deactivated student except removing a guardian. */
export function studentInactive(): DomainError {
  return new DomainError('STUDENT_INACTIVE', 'The student is deactivated', 'conflict');
}

/** A reactivation of a student who is already active. */
export function studentAlreadyActive(): DomainError {
  return new DomainError('STUDENT_ALREADY_ACTIVE', 'The student is already active', 'conflict');
}

/**
 * A move or reactivation named a circle outside the student's mosque (that is a transfer), or
 * a transfer named a circle outside the target mosque.
 */
export function circleNotInMosque(): DomainError {
  return new DomainError(
    'CIRCLE_NOT_IN_MOSQUE',
    'The circle does not belong to that mosque',
    'validation',
  );
}

/** A transfer into the student's current mosque (that is a move, or a reactivation). */
export function sameMosque(): DomainError {
  return new DomainError(
    'SAME_MOSQUE',
    'The student already belongs to this mosque; move or reactivate them instead',
    'validation',
  );
}

/** No transfer code matches what was typed. */
export function invalidTransferCode(): DomainError {
  return new DomainError('INVALID_TRANSFER_CODE', 'Invalid transfer code', 'validation');
}

export function transferCodeExpired(): DomainError {
  return new DomainError('TRANSFER_CODE_EXPIRED', 'The transfer code has expired', 'conflict');
}

export function transferCodeUsed(): DomainError {
  return new DomainError('TRANSFER_CODE_USED', 'The transfer code was already used', 'conflict');
}

/** A newer code was created for the student. */
export function transferCodeRevoked(): DomainError {
  return new DomainError('TRANSFER_CODE_REVOKED', 'The transfer code was replaced', 'conflict');
}

/** The account is not an active guardian of the student. */
export function guardianNotFound(): DomainError {
  return new DomainError('GUARDIAN_NOT_FOUND', 'Guardian not found', 'not_found');
}

/** The idempotency key already created a student from another request (body or circle). */
export function idempotencyKeyReused(): DomainError {
  return new DomainError(
    'IDEMPOTENCY_KEY_REUSED',
    'This idempotency key was already used for a different student',
    'conflict',
  );
}

/**
 * The manager of a deactivated mosque asked for a transfer code: while the mosque is deactivated
 * only the platform admin releases its students.
 */
export function releaseNeedsAdmin(): DomainError {
  return new DomainError(
    'MOSQUE_DEACTIVATED',
    'The mosque is deactivated; ask the platform admin for the transfer code',
    'conflict',
  );
}

/** The platform admin asked for a transfer code of an active mosque's student (its manager's job). */
export function mosqueActive(): DomainError {
  return new DomainError(
    'MOSQUE_ACTIVE',
    "The mosque is active; its manager issues the student's transfer code",
    'conflict',
  );
}
