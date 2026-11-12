import { DomainError } from '../../../shared/domain/domain-error';
import { newId } from '../../../shared/domain/ids';
import type { PhoneNumber } from '../../../shared/domain/phone-number';

const MIN_PASSWORD_LENGTH = 8;
export const PERSON_NAME_MAX_LENGTH = 120;

export function assertPasswordPolicy(plain: string): void {
  if (plain.length < MIN_PASSWORD_LENGTH) {
    throw new DomainError(
      'PASSWORD_TOO_SHORT',
      `Password must be at least ${MIN_PASSWORD_LENGTH} characters`,
      'validation',
    );
  }
}

/** A person's display name: trimmed, 1–120 characters (INVALID_NAME otherwise). */
export function normalizePersonName(raw: string): string {
  const name = raw.trim();
  if (name.length === 0 || name.length > PERSON_NAME_MAX_LENGTH) {
    throw new DomainError(
      'INVALID_NAME',
      `Name must be 1–${PERSON_NAME_MAX_LENGTH} characters`,
      'validation',
    );
  }
  return name;
}

/** The owner admin cannot be removed or given a code by another admin. */
export function ownerAdmin(): DomainError {
  return new DomainError(
    'OWNER_ADMIN',
    'The owner admin is managed on the server only',
    'forbidden',
  );
}

export interface AccountProps {
  id: string;
  phone: string;
  /** Null until someone names the account (accounts created before names existed). */
  fullName: string | null;
  passwordHash: string | null;
  isPlatformAdmin: boolean;
  /** The platform admin created on the server (cli:create-admin); it can never be removed. */
  isOwnerAdmin: boolean;
  createdAt: Date;
}

export class Account {
  private constructor(private props: AccountProps) {}

  static create(phone: PhoneNumber): Account {
    return new Account({
      id: newId(),
      phone: phone.e164,
      fullName: null,
      passwordHash: null,
      isPlatformAdmin: false,
      isOwnerAdmin: false,
      createdAt: new Date(),
    });
  }

  static restore(props: AccountProps): Account {
    return new Account({ ...props });
  }

  get id(): string {
    return this.props.id;
  }
  get phone(): string {
    return this.props.phone;
  }
  get fullName(): string | null {
    return this.props.fullName;
  }
  get passwordHash(): string | null {
    return this.props.passwordHash;
  }
  get isPlatformAdmin(): boolean {
    return this.props.isPlatformAdmin;
  }
  get isOwnerAdmin(): boolean {
    return this.props.isOwnerAdmin;
  }
  get createdAt(): Date {
    return this.props.createdAt;
  }

  rename(name: string): void {
    this.props.fullName = normalizePersonName(name);
  }

  /** Call after the application layer has enforced the policy and hashed the password. */
  setPasswordHash(hash: string): void {
    this.props.passwordHash = hash;
  }

  promoteToPlatformAdmin(): void {
    this.props.isPlatformAdmin = true;
  }

  /** Only cli:create-admin calls this: the owner chose this account on the server. */
  makeOwnerAdmin(): void {
    this.props.isPlatformAdmin = true;
    this.props.isOwnerAdmin = true;
  }

  /** Removes the admin role; the account's other roles live elsewhere and are kept. */
  demoteFromPlatformAdmin(): void {
    if (this.props.isOwnerAdmin) throw ownerAdmin();
    this.props.isPlatformAdmin = false;
  }
}
