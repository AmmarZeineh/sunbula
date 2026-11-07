import { DomainError } from '../../../shared/domain/domain-error';

/** Any change to a deactivated student except removing a guardian. */
export function studentInactive(): DomainError {
  return new DomainError('STUDENT_INACTIVE', 'The student is deactivated', 'conflict');
}

/** A move within a mosque named a circle of another mosque (that is a transfer). */
export function circleNotInMosque(): DomainError {
  return new DomainError(
    'CIRCLE_NOT_IN_MOSQUE',
    "The circle does not belong to the student's mosque",
    'validation',
  );
}

/** The account is not an active guardian of the student. */
export function guardianNotFound(): DomainError {
  return new DomainError('GUARDIAN_NOT_FOUND', 'Guardian not found', 'not_found');
}
