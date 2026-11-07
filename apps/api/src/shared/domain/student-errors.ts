import { DomainError } from './domain-error';

/** Shared by the students module and AccessPolicy, so every module answers alike. */
export function studentNotFound(): DomainError {
  return new DomainError('STUDENT_NOT_FOUND', 'Student not found', 'not_found');
}
