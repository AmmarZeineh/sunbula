import { DomainError } from './domain-error';

/** Shared by the circles module and AccessPolicy, so every module answers alike. */
export function circleNotFound(): DomainError {
  return new DomainError('CIRCLE_NOT_FOUND', 'Circle not found', 'not_found');
}

/** Any teaching or management write on an archived circle. */
export function circleArchived(): DomainError {
  return new DomainError('CIRCLE_ARCHIVED', 'The circle is archived', 'conflict');
}
