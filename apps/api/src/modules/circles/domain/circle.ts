import { circleArchived } from '../../../shared/domain/circle-errors';
import type { Clock } from '../../../shared/domain/clock';
import { DomainError } from '../../../shared/domain/domain-error';
import { newId } from '../../../shared/domain/ids';

export const CIRCLE_NAME_MAX_LENGTH = 120;

export type CircleStatus = 'ACTIVE' | 'ARCHIVED';

export interface CircleProps {
  id: string;
  mosqueId: string;
  name: string;
  teacherAccountId: string;
  /** Weekdays the circle meets, 0=Sunday..6=Saturday, distinct and ascending. */
  scheduleDays: number[];
  status: CircleStatus;
  createdAt: Date;
  archivedAt: Date | null;
}

export interface NewCircle {
  mosqueId: string;
  name: string;
  teacherAccountId: string;
  scheduleDays: readonly number[];
}

function normalizeName(raw: string): string {
  const name = raw.trim();
  if (name.length === 0 || name.length > CIRCLE_NAME_MAX_LENGTH) {
    throw new DomainError(
      'INVALID_CIRCLE_NAME',
      `Circle name must be 1–${CIRCLE_NAME_MAX_LENGTH} characters`,
      'validation',
    );
  }
  return name;
}

function normalizeScheduleDays(days: readonly number[]): number[] {
  const valid =
    days.length > 0 &&
    days.every((d) => Number.isInteger(d) && d >= 0 && d <= 6) &&
    new Set(days).size === days.length;
  if (!valid) {
    throw new DomainError(
      'INVALID_SCHEDULE_DAYS',
      'Schedule days must be at least one distinct weekday from 0 (Sunday) to 6 (Saturday)',
      'validation',
    );
  }
  return [...days].sort((a, b) => a - b);
}

/** Archiving a circle that still has active students. */
export function circleHasStudents(): DomainError {
  return new DomainError(
    'CIRCLE_HAS_STUDENTS',
    "Move or deactivate the circle's students before archiving it",
    'conflict',
  );
}

/** A study circle in a mosque with exactly one teacher. Never deleted: it is archived instead. */
export class Circle {
  private constructor(private props: CircleProps) {}

  static create(input: NewCircle, clock: Clock): Circle {
    return new Circle({
      id: newId(),
      mosqueId: input.mosqueId,
      name: normalizeName(input.name),
      teacherAccountId: input.teacherAccountId,
      scheduleDays: normalizeScheduleDays(input.scheduleDays),
      status: 'ACTIVE',
      createdAt: clock.now(),
      archivedAt: null,
    });
  }

  static restore(props: CircleProps): Circle {
    return new Circle({ ...props, scheduleDays: [...props.scheduleDays] });
  }

  get id(): string {
    return this.props.id;
  }
  get mosqueId(): string {
    return this.props.mosqueId;
  }
  get name(): string {
    return this.props.name;
  }
  get teacherAccountId(): string {
    return this.props.teacherAccountId;
  }
  get scheduleDays(): readonly number[] {
    return this.props.scheduleDays;
  }
  get status(): CircleStatus {
    return this.props.status;
  }
  get isActive(): boolean {
    return this.props.status === 'ACTIVE';
  }
  get createdAt(): Date {
    return this.props.createdAt;
  }
  get archivedAt(): Date | null {
    return this.props.archivedAt;
  }

  /** Throws 409 CIRCLE_ARCHIVED; used before any change to the circle or its teacher. */
  assertActive(): void {
    if (!this.isActive) throw circleArchived();
  }

  rename(name: string): void {
    this.assertActive();
    this.props.name = normalizeName(name);
  }

  reschedule(days: readonly number[]): void {
    this.assertActive();
    this.props.scheduleDays = normalizeScheduleDays(days);
  }

  /** The previous teacher keeps their account; only the role moves. */
  assignTeacher(accountId: string): void {
    this.assertActive();
    this.props.teacherAccountId = accountId;
  }

  /** Idempotent: a repeated call keeps the first archive time. */
  archive(clock: Clock): void {
    if (!this.isActive) return;
    this.props.status = 'ARCHIVED';
    this.props.archivedAt = clock.now();
  }

  toProps(): CircleProps {
    return { ...this.props, scheduleDays: [...this.props.scheduleDays] };
  }
}
