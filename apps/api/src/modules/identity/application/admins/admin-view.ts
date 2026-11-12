import { DomainError } from '../../../../shared/domain/domain-error';
import type { Account } from '../../domain/account';

/** What the platform admin sees of another admin (GET /admin/admins). */
export interface AdminView {
  accountId: string;
  /** E.164. */
  phone: string;
  fullName: string | null;
  hasPassword: boolean;
  isOwner: boolean;
}

export function adminView(account: Account): AdminView {
  return {
    accountId: account.id,
    phone: account.phone,
    fullName: account.fullName,
    hasPassword: account.passwordHash !== null,
    isOwner: account.isOwnerAdmin,
  };
}

export function alreadyAdmin(): DomainError {
  return new DomainError('ALREADY_ADMIN', 'The account is already a platform admin', 'conflict');
}

export function cannotRevokeSelf(): DomainError {
  return new DomainError('CANNOT_REVOKE_SELF', 'An admin cannot remove themselves', 'conflict');
}
