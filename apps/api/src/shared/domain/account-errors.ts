import { DomainError } from './domain-error';

/**
 * Refused invite reissue: the account already has a password and the actor may not reset it
 * (a fresh code lets its holder set a new password, i.e. take the account over).
 */
export function accountAlreadyActive(): DomainError {
  return new DomainError(
    'ACCOUNT_ALREADY_ACTIVE',
    'The account is already active and cannot be reset by you',
    'conflict',
  );
}

export function accountNotFound(): DomainError {
  return new DomainError('ACCOUNT_NOT_FOUND', 'Account not found', 'not_found');
}
