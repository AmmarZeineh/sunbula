import type { LocalDate } from '../../../shared/domain/local-date';
import type { CircleEnrollment } from '../domain/circle-enrollment';

export interface RosterStudent {
  id: string;
  fullName: string;
}

/** A student who was in the circle on some date, with where they are now. */
export interface DatedRosterStudent extends RosterStudent {
  status: 'ACTIVE' | 'INACTIVE';
  /** The student's mosque now (the last one when INACTIVE). */
  currentMosqueId: string | null;
}

/** Read model of who is (and was) in a circle, over the students module's tables. */
export interface AttendanceRoster {
  /** The ACTIVE students currently placed in the circle, oldest first. */
  currentStudents(circleId: string): Promise<RosterStudent[]>;
  /**
   * The students (any status now) with an enrollment in the circle that covers the local date
   * (see enrollmentCovers), oldest first.
   */
  studentsEnrolledOn(circleId: string, date: LocalDate): Promise<DatedRosterStudent[]>;
  /**
   * Locks the students' rows (SELECT ... FOR UPDATE, in id order) until the surrounding
   * transaction ends, so their enrollments hold still while records are checked against them.
   */
  lockStudents(studentIds: readonly string[]): Promise<void>;
  /** Every enrollment, past and open, of the given students in the circle. */
  enrollmentsInCircle(circleId: string, studentIds: readonly string[]): Promise<CircleEnrollment[]>;
}

export const ATTENDANCE_ROSTER = Symbol('ATTENDANCE_ROSTER');
