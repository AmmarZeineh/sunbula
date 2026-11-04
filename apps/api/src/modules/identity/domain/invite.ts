import type { Clock } from '../../../shared/domain/clock';
import { DomainError } from '../../../shared/domain/domain-error';
import { newId } from '../../../shared/domain/ids';
import { InviteCode } from './invite-code';

const VALIDITY_MS = 7 * 24 * 60 * 60 * 1000;
const MAX_FAILED_ATTEMPTS = 5;

export interface InviteProps {
  id: string;
  accountId: string;
  codeHash: string;
  expiresAt: Date;
  failedAttempts: number;
  usedAt: Date | null;
  revokedAt: Date | null;
  issuedBy: string;
  createdAt: Date;
}

export class Invite {
  private constructor(private props: InviteProps) {}

  static issue(
    accountId: string,
    issuedBy: string,
    clock: Clock,
    pepper: string,
  ): { invite: Invite; plainCode: string } {
    const { plain, hash } = InviteCode.generate(pepper);
    const issuedAt = clock.now();
    const invite = new Invite({
      id: newId(),
      accountId,
      codeHash: hash,
      expiresAt: new Date(issuedAt.getTime() + VALIDITY_MS),
      failedAttempts: 0,
      usedAt: null,
      revokedAt: null,
      issuedBy,
      createdAt: issuedAt,
    });
    return { invite, plainCode: plain };
  }

  static restore(props: InviteProps): Invite {
    return new Invite({ ...props });
  }

  get id(): string {
    return this.props.id;
  }
  get accountId(): string {
    return this.props.accountId;
  }
  get codeHash(): string {
    return this.props.codeHash;
  }
  get expiresAt(): Date {
    return this.props.expiresAt;
  }
  get failedAttempts(): number {
    return this.props.failedAttempts;
  }
  get usedAt(): Date | null {
    return this.props.usedAt;
  }
  get revokedAt(): Date | null {
    return this.props.revokedAt;
  }
  get issuedBy(): string {
    return this.props.issuedBy;
  }
  get createdAt(): Date {
    return this.props.createdAt;
  }

  redeem(plainCodeHash: string, clock: Clock): void {
    const now = clock.now();
    if (this.props.revokedAt) {
      throw new DomainError('INVITE_REVOKED', 'Invite was revoked', 'conflict');
    }
    if (this.props.usedAt) {
      throw new DomainError('INVITE_USED', 'Invite was already used', 'conflict');
    }
    if (this.props.failedAttempts >= MAX_FAILED_ATTEMPTS) {
      throw new DomainError('INVITE_LOCKED', 'Too many failed attempts', 'conflict');
    }
    if (now.getTime() > this.props.expiresAt.getTime()) {
      throw new DomainError('INVITE_EXPIRED', 'Invite has expired', 'conflict');
    }
    if (plainCodeHash !== this.props.codeHash) {
      throw new DomainError('INVITE_CODE_MISMATCH', 'Invite code does not match', 'unauthorized');
    }
    this.props.usedAt = now;
  }

  registerFailure(): void {
    this.props.failedAttempts += 1;
  }

  revoke(clock: Clock): void {
    this.props.revokedAt ??= clock.now();
  }
}
