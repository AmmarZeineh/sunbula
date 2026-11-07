import { DomainError } from '../../../shared/domain/domain-error';
import { newId } from '../../../shared/domain/ids';
import type { PhoneNumber } from '../../../shared/domain/phone-number';

const MIN_PASSWORD_LENGTH = 8;

export function assertPasswordPolicy(plain: string): void {
  if (plain.length < MIN_PASSWORD_LENGTH) {
    throw new DomainError(
      'PASSWORD_TOO_SHORT',
      `Password must be at least ${MIN_PASSWORD_LENGTH} characters`,
      'validation',
    );
  }
}

export interface AccountProps {
  id: string;
  phone: string;
  passwordHash: string | null;
  isPlatformAdmin: boolean;
  createdAt: Date;
}

export class Account {
  private constructor(private props: AccountProps) {}

  static create(phone: PhoneNumber): Account {
    return new Account({
      id: newId(),
      phone: phone.e164,
      passwordHash: null,
      isPlatformAdmin: false,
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
  get passwordHash(): string | null {
    return this.props.passwordHash;
  }
  get isPlatformAdmin(): boolean {
    return this.props.isPlatformAdmin;
  }
  get createdAt(): Date {
    return this.props.createdAt;
  }

  /** Call after the application layer has enforced the policy and hashed the password. */
  setPasswordHash(hash: string): void {
    this.props.passwordHash = hash;
  }

  promoteToPlatformAdmin(): void {
    this.props.isPlatformAdmin = true;
  }
}
