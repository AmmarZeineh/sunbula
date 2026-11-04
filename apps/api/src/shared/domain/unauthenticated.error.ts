import { DomainError } from './domain-error';

/** Missing, malformed, forged or expired access token. */
export function unauthenticatedError(): DomainError {
  return new DomainError('UNAUTHENTICATED', 'Authentication required', 'unauthorized');
}
