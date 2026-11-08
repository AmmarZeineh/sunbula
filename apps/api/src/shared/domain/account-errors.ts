import { DomainError } from './domain-error';

/**
 * Refused mosque-level invite reissue: the account already has a password (a fresh code lets
 * its holder set a new one, i.e. take the account over). Only the platform admin resets it.
 */
export function accountAlreadyActive(): DomainError {
  return new DomainError(
    'ACCOUNT_ALREADY_ACTIVE',
    'The account already has a password; only the platform admin can reset it',
    'conflict',
  );
}

export function accountNotFound(): DomainError {
  return new DomainError('ACCOUNT_NOT_FOUND', 'Account not found', 'not_found');
}
