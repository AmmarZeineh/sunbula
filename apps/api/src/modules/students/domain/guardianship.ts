import type { Clock } from '../../../shared/domain/clock';
import { DomainError } from '../../../shared/domain/domain-error';
import { newId } from '../../../shared/domain/ids';
import { PhoneNumber } from '../../../shared/domain/phone-number';

/** At most this many active guardians per student (e.g. mother, father, grandparents). */
export const MAX_GUARDIANS = 4;

export interface GuardianshipProps {
  id: string;
  studentId: string;
  accountId: string;
  /** The account that added the guardian. */
  addedBy: string;
  addedAt: Date;
  removedAt: Date | null;
}

function tooManyGuardians(): DomainError {
  return new DomainError(
    'TOO_MANY_GUARDIANS',
    `A student can have at most ${MAX_GUARDIANS} guardians`,
    'validation',
  );
}

/** A guardian as given for a new student: a number as typed and the name to show. */
export interface GuardianInput {
  phone: string;
  name: string;
}

export interface ParsedGuardian {
  phone: PhoneNumber;
  name: string;
}

/**
 * The guardians given for a new student: each number parsed to E.164 (INVALID_PHONE), the same
 * number written differently counted once (the first entry's name wins), 1–4 distinct
 * numbers, first-seen order. Names are checked when the account is resolved.
 */
export function parseGuardians(raw: readonly GuardianInput[]): ParsedGuardian[] {
  const byE164 = new Map<string, ParsedGuardian>();
  for (const { phone: value, name } of raw) {
    const phone = PhoneNumber.parse(value);
    if (!byE164.has(phone.e164)) byE164.set(phone.e164, { phone, name });
  }
  if (byE164.size === 0) {
    throw new DomainError(
      'GUARDIAN_REQUIRED',
      'At least one guardian phone is required',
      'validation',
    );
  }
  if (byE164.size > MAX_GUARDIANS) throw tooManyGuardians();
  return [...byE164.values()];
}

/** Before adding a guardian to a student that already has `activeCount` of them. */
export function assertCanAddGuardian(activeCount: number): void {
  if (activeCount >= MAX_GUARDIANS) throw tooManyGuardians();
}

/** A student always keeps at least one guardian: add the new number before removing the old. */
export function assertCanRemoveGuardian(activeCount: number): void {
  if (activeCount <= 1) {
    throw new DomainError(
      'LAST_GUARDIAN',
      "The student's only guardian cannot be removed",
      'conflict',
    );
  }
}

/** An account following a student. Removal keeps the row (history); re-adding makes a new one. */
export class Guardianship {
  private constructor(private props: GuardianshipProps) {}

  static add(
    input: { studentId: string; accountId: string; addedBy: string },
    clock: Clock,
  ): Guardianship {
    return new Guardianship({ id: newId(), ...input, addedAt: clock.now(), removedAt: null });
  }

  static restore(props: GuardianshipProps): Guardianship {
    return new Guardianship({ ...props });
  }

  get id(): string {
    return this.props.id;
  }
  get studentId(): string {
    return this.props.studentId;
  }
  get accountId(): string {
    return this.props.accountId;
  }
  get addedAt(): Date {
    return this.props.addedAt;
  }
  get removedAt(): Date | null {
    return this.props.removedAt;
  }
  get isActive(): boolean {
    return this.props.removedAt === null;
  }

  /** Idempotent: a repeated call keeps the first removal time. */
  remove(clock: Clock): void {
    if (this.isActive) this.props.removedAt = clock.now();
  }

  toProps(): GuardianshipProps {
    return { ...this.props };
  }
}
