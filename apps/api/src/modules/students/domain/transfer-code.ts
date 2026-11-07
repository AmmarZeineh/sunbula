import type { Clock } from '../../../shared/domain/clock';
import { newId } from '../../../shared/domain/ids';
import { transferCodeExpired, transferCodeRevoked, transferCodeUsed } from './errors';

export const TRANSFER_CODE_VALIDITY_MS = 7 * 24 * 60 * 60 * 1000;

export interface TransferCodeProps {
  id: string;
  studentId: string;
  /** Only the hash is stored; the plain code is shown once, to its creator. */
  codeHash: string;
  expiresAt: Date;
  usedAt: Date | null;
  revokedAt: Date | null;
  /** The guardian or manager who released the student. */
  createdBy: string;
  createdAt: Date;
}

/**
 * A family's consent to move a student to another mosque: whoever holds the code may enroll
 * the student in their mosque, once, within 7 days. A newer code revokes the older ones.
 */
export class TransferCode {
  private constructor(private props: TransferCodeProps) {}

  static issue(
    input: { studentId: string; codeHash: string; createdBy: string },
    clock: Clock,
  ): TransferCode {
    const createdAt = clock.now();
    return new TransferCode({
      id: newId(),
      ...input,
      expiresAt: new Date(createdAt.getTime() + TRANSFER_CODE_VALIDITY_MS),
      usedAt: null,
      revokedAt: null,
      createdAt,
    });
  }

  static restore(props: TransferCodeProps): TransferCode {
    return new TransferCode({ ...props });
  }

  get id(): string {
    return this.props.id;
  }
  get studentId(): string {
    return this.props.studentId;
  }
  get expiresAt(): Date {
    return this.props.expiresAt;
  }
  get usedAt(): Date | null {
    return this.props.usedAt;
  }
  get revokedAt(): Date | null {
    return this.props.revokedAt;
  }

  /** 409 TRANSFER_CODE_REVOKED / _USED / _EXPIRED, checked in that order; else marks it used. */
  redeem(clock: Clock): void {
    const now = clock.now();
    if (this.props.revokedAt) throw transferCodeRevoked();
    if (this.props.usedAt) throw transferCodeUsed();
    if (now.getTime() > this.props.expiresAt.getTime()) throw transferCodeExpired();
    this.props.usedAt = now;
  }

  /** Idempotent: a repeated call keeps the first revocation time. */
  revoke(clock: Clock): void {
    this.props.revokedAt ??= clock.now();
  }

  toProps(): TransferCodeProps {
    return { ...this.props };
  }
}
