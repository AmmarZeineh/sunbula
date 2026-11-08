import type { AyahRange } from '../../quran';
import type { StayEnrollment } from '../domain/attention-rules';

export const DASHBOARD_READ = Symbol('DASHBOARD_READ');

export interface ActiveCircle {
  id: string;
  name: string;
  /** The teacher's phone in E.164. */
  teacherPhone: string;
  /** Null while the teacher's account has no name. */
  teacherName: string | null;
  /** Weekdays the circle meets, 0 = Sunday. */
  scheduleDays: number[];
  createdAt: Date;
}

export interface CircleAttendanceCounts {
  circleId: string;
  /** PRESENT + LATE records. */
  attended: number;
  /** All records. */
  total: number;
}

export interface CircleRecitation {
  circleId: string;
  studentId: string;
  range: AyahRange;
}

export interface ActiveStudent {
  id: string;
  fullName: string;
  circleName: string;
  /** Every enrollment of the student, past and open, in any mosque (see mosqueStayStartedAt). */
  enrollments: readonly StayEnrollment[];
}

/** Inclusive range of local dates (YYYY-MM-DD). */
export interface DateRange {
  from: string;
  to: string;
}

/**
 * The dashboard's reads over the circles, students, attendance, and recitation tables of one
 * mosque. Every result is limited to records whose mosqueId is the given mosque.
 */
export interface DashboardReadPort {
  /** The mosque's ACTIVE circles, oldest first. */
  activeCircles(mosqueId: string): Promise<ActiveCircle[]>;
  /** ACTIVE students currently in each of the circles; circles without students are absent. */
  activeStudentCounts(mosqueId: string, circleIds: readonly string[]): Promise<Map<string, number>>;
  /** Attendance counts per circle over the sessions dated in the range. */
  attendanceCounts(
    mosqueId: string,
    circleIds: readonly string[],
    dates: DateRange,
  ): Promise<CircleAttendanceCounts[]>;
  /** Recitations not graded REPEAT recorded in [from, to) for the circles. */
  passingRecitations(
    mosqueId: string,
    circleIds: readonly string[],
    recordedIn: { from: Date; to: Date },
  ): Promise<CircleRecitation[]>;
  /** The mosque's current ACTIVE students. */
  activeStudents(mosqueId: string): Promise<ActiveStudent[]>;
  /** When each student last recited in the mosque (any grade); students who never did are absent. */
  lastRecitationTimes(mosqueId: string, studentIds: readonly string[]): Promise<Map<string, Date>>;
  /** ABSENT records per student over the mosque's sessions dated in the range. */
  absenceCounts(
    mosqueId: string,
    studentIds: readonly string[],
    dates: DateRange,
  ): Promise<Map<string, number>>;
  /** The dates of the circles' sessions in the range, per circle. */
  sessionDates(circleIds: readonly string[], dates: DateRange): Promise<Map<string, Set<string>>>;
}
