import { circleArchived } from '../../../shared/domain/circle-errors';
import type { Clock } from '../../../shared/domain/clock';
import { DomainError } from '../../../shared/domain/domain-error';
import { newId } from '../../../shared/domain/ids';
import type { StudentGender } from '../../../shared/domain/student-gender';
import { Enrollment, type EnrollmentProps } from './enrollment';
import { circleNotInMosque, sameMosque, studentAlreadyActive, studentInactive } from './errors';

export const STUDENT_NAME_MAX_LENGTH = 120;

export type StudentStatus = 'ACTIVE' | 'INACTIVE';

export interface StudentProps {
  id: string;
  fullName: string;
  /** Null only for students added before genders were recorded. */
  gender: StudentGender | null;
  status: StudentStatus;
  /** Null exactly when the student is INACTIVE. */
  currentCircleId: string | null;
  /** The current mosque, or the last one for an INACTIVE student; always set. */
  currentMosqueId: string;
  createdAt: Date;
}

/** What placing a student needs to know about a circle. */
export interface CirclePlacement {
  id: string;
  mosqueId: string;
  isActive: boolean;
}

function normalizeName(raw: string): string {
  const name = raw.trim();
  if (name.length === 0 || name.length > STUDENT_NAME_MAX_LENGTH) {
    throw new DomainError(
      'INVALID_STUDENT_NAME',
      `Student name must be 1–${STUDENT_NAME_MAX_LENGTH} characters`,
      'validation',
    );
  }
  return name;
}

/**
 * A student (no account of their own) in exactly one circle at a time. Invariant: an ACTIVE
 * student has exactly one open enrollment, matching currentCircleId/currentMosqueId; an
 * INACTIVE one has none and no current circle, but keeps its last mosque so that mosque's
 * manager still sees the record. Never deleted.
 */
export class Student {
  /** Enrollments opened or ended since load, in the order they must be written. */
  private readonly changes: Enrollment[] = [];

  private constructor(
    private props: StudentProps,
    private open: Enrollment | null,
  ) {}

  static create(
    input: { fullName: string; gender: StudentGender; circle: CirclePlacement },
    clock: Clock,
  ): Student {
    if (!input.circle.isActive) throw circleArchived();
    const student = new Student(
      {
        id: newId(),
        fullName: normalizeName(input.fullName),
        gender: input.gender,
        status: 'ACTIVE',
        currentCircleId: input.circle.id,
        currentMosqueId: input.circle.mosqueId,
        createdAt: clock.now(),
      },
      null,
    );
    student.enroll(input.circle, clock);
    return student;
  }

  /** Throws when the stored rows break the enrollment invariant (they never should). */
  static restore(props: StudentProps, openEnrollment: EnrollmentProps | null): Student {
    const consistent =
      props.status === 'ACTIVE'
        ? openEnrollment !== null &&
          openEnrollment.endedAt === null &&
          openEnrollment.circleId === props.currentCircleId &&
          openEnrollment.mosqueId === props.currentMosqueId
        : openEnrollment === null && props.currentCircleId === null;
    if (!consistent) {
      throw new Error(`Student ${props.id} breaks the one-open-enrollment invariant`);
    }
    return new Student({ ...props }, openEnrollment && Enrollment.restore(openEnrollment));
  }

  get id(): string {
    return this.props.id;
  }
  get fullName(): string {
    return this.props.fullName;
  }
  get gender(): StudentGender | null {
    return this.props.gender;
  }
  get status(): StudentStatus {
    return this.props.status;
  }
  get isActive(): boolean {
    return this.props.status === 'ACTIVE';
  }
  get currentCircleId(): string | null {
    return this.props.currentCircleId;
  }
  get currentMosqueId(): string {
    return this.props.currentMosqueId;
  }
  get createdAt(): Date {
    return this.props.createdAt;
  }
  get openEnrollment(): Enrollment | null {
    return this.open;
  }

  /** Throws 409 STUDENT_INACTIVE. */
  assertActive(): void {
    if (!this.isActive) throw studentInactive();
  }

  /** Throws 409 STUDENT_ALREADY_ACTIVE. */
  assertInactive(): void {
    if (this.isActive) throw studentAlreadyActive();
  }

  rename(fullName: string): void {
    this.assertActive();
    this.props.fullName = normalizeName(fullName);
  }

  changeGender(gender: StudentGender): void {
    this.assertActive();
    this.props.gender = gender;
  }

  /**
   * Moves to another circle of the same mosque (another mosque is a transfer): ends the open
   * enrollment and opens one in the target. A move to the current circle changes nothing.
   */
  moveTo(circle: CirclePlacement, clock: Clock): void {
    this.assertActive();
    if (circle.mosqueId !== this.props.currentMosqueId) throw circleNotInMosque();
    if (!circle.isActive) throw circleArchived();
    if (circle.id === this.props.currentCircleId) return;
    this.endOpenEnrollment(clock);
    this.props.currentCircleId = circle.id;
    this.enroll(circle, clock);
  }

  /**
   * Moves to an active circle of another mosque: ends the open enrollment, if any, and opens one
   * in the target, which becomes the current mosque; a deactivated student becomes ACTIVE again.
   * 400 SAME_MOSQUE for the current mosque (use moveTo or reactivateInto), 400
   * CIRCLE_NOT_IN_MOSQUE when the circle is not in `mosqueId`.
   */
  transferTo(mosqueId: string, circle: CirclePlacement, clock: Clock): void {
    if (mosqueId === this.props.currentMosqueId) throw sameMosque();
    if (circle.mosqueId !== mosqueId) throw circleNotInMosque();
    if (!circle.isActive) throw circleArchived();
    this.endOpenEnrollment(clock);
    this.props.status = 'ACTIVE';
    this.props.currentMosqueId = mosqueId;
    this.props.currentCircleId = circle.id;
    this.enroll(circle, clock);
  }

  /**
   * Places a deactivated student in an active circle of its last mosque again: opens an
   * enrollment there and makes it ACTIVE. 409 STUDENT_ALREADY_ACTIVE, 400 CIRCLE_NOT_IN_MOSQUE,
   * 409 CIRCLE_ARCHIVED.
   */
  reactivateInto(circle: CirclePlacement, clock: Clock): void {
    this.assertInactive();
    if (circle.mosqueId !== this.props.currentMosqueId) throw circleNotInMosque();
    if (!circle.isActive) throw circleArchived();
    this.props.status = 'ACTIVE';
    this.props.currentCircleId = circle.id;
    this.enroll(circle, clock);
  }

  /** Leaves the circle and ends the open enrollment; keeps the last mosque. Idempotent. */
  deactivate(clock: Clock): void {
    if (!this.isActive) return;
    this.endOpenEnrollment(clock);
    this.props.status = 'INACTIVE';
    this.props.currentCircleId = null;
  }

  /** Enrollments to write on save: ended ones come before the one opened after them. */
  enrollmentChanges(): readonly Enrollment[] {
    return [...this.changes];
  }

  toProps(): StudentProps {
    return { ...this.props };
  }

  private enroll(circle: CirclePlacement, clock: Clock): void {
    this.open = Enrollment.open(
      { studentId: this.props.id, circleId: circle.id, mosqueId: circle.mosqueId },
      clock,
    );
    this.changes.push(this.open);
  }

  private endOpenEnrollment(clock: Clock): void {
    if (!this.open) return;
    this.open.end(clock);
    this.changes.push(this.open);
    this.open = null;
  }
}
