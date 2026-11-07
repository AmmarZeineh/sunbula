import type { CircleEnrollment } from '../domain/circle-enrollment';

export interface RosterStudent {
  id: string;
  fullName: string;
}

/** Read model of who is (and was) in a circle, over the students module's tables. */
export interface AttendanceRoster {
  /** The ACTIVE students currently placed in the circle, oldest first. */
  currentStudents(circleId: string): Promise<RosterStudent[]>;
  /** Every enrollment, past and open, of the given students in the circle. */
  enrollmentsInCircle(circleId: string, studentIds: readonly string[]): Promise<CircleEnrollment[]>;
}

export const ATTENDANCE_ROSTER = Symbol('ATTENDANCE_ROSTER');
