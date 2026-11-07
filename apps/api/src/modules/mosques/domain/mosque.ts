import type { Clock } from '../../../shared/domain/clock';
import { DomainError } from '../../../shared/domain/domain-error';
import { newId } from '../../../shared/domain/ids';

export const MOSQUE_NAME_MAX_LENGTH = 120;

export type MosqueStatus = 'ACTIVE' | 'DEACTIVATED';

export interface MosqueProps {
  id: string;
  name: string;
  status: MosqueStatus;
  managerAccountId: string;
  createdAt: Date;
  deactivatedAt: Date | null;
}

function normalizeName(raw: string): string {
  const name = raw.trim();
  if (name.length === 0 || name.length > MOSQUE_NAME_MAX_LENGTH) {
    throw new DomainError(
      'INVALID_MOSQUE_NAME',
      `Mosque name must be 1–${MOSQUE_NAME_MAX_LENGTH} characters`,
      'validation',
    );
  }
  return name;
}

/** A mosque with exactly one manager. Never deleted: it is deactivated instead. */
export class Mosque {
  private constructor(private props: MosqueProps) {}

  static create(name: string, managerAccountId: string, clock: Clock): Mosque {
    return new Mosque({
      id: newId(),
      name: normalizeName(name),
      status: 'ACTIVE',
      managerAccountId,
      createdAt: clock.now(),
      deactivatedAt: null,
    });
  }

  static restore(props: MosqueProps): Mosque {
    return new Mosque({ ...props });
  }

  get id(): string {
    return this.props.id;
  }
  get name(): string {
    return this.props.name;
  }
  get status(): MosqueStatus {
    return this.props.status;
  }
  get isActive(): boolean {
    return this.props.status === 'ACTIVE';
  }
  get managerAccountId(): string {
    return this.props.managerAccountId;
  }
  get createdAt(): Date {
    return this.props.createdAt;
  }
  get deactivatedAt(): Date | null {
    return this.props.deactivatedAt;
  }

  rename(name: string): void {
    this.props.name = normalizeName(name);
  }

  /** The previous manager keeps their account; only the role moves. */
  assignManager(accountId: string): void {
    this.props.managerAccountId = accountId;
  }

  /** Idempotent: a repeated call keeps the first deactivation time. */
  deactivate(clock: Clock): void {
    if (!this.isActive) return;
    this.props.status = 'DEACTIVATED';
    this.props.deactivatedAt = clock.now();
  }

  /** Idempotent. */
  reactivate(): void {
    this.props.status = 'ACTIVE';
    this.props.deactivatedAt = null;
  }

  toProps(): MosqueProps {
    return { ...this.props };
  }
}
