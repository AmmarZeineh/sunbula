/** Mirrors the Mosque status column; shared code may not import the mosques module. */
export type MosqueAccessStatus = 'ACTIVE' | 'DEACTIVATED';

/** Mirrors the Circle columns AccessPolicy needs; shared code may not import the circles module. */
export interface CircleAccess {
  mosqueId: string;
  teacherAccountId: string;
  status: 'ACTIVE' | 'ARCHIVED';
}

/** Where a student is now. Both are null-safe: a deactivated student has no current circle. */
export interface StudentPlacement {
  currentCircleId: string | null;
  currentMosqueId: string | null;
}

/**
 * Read model behind AccessPolicy. Task 8 backs the admin flag, Task 9 the mosque lookups,
 * Task 10 the circle lookup, Task 11 the student, guardian and enrollment lookups.
 */
export interface AccessReadPort {
  isPlatformAdmin(accountId: string): Promise<boolean>;
  /** The current manager's account id, or null when the mosque does not exist. */
  managerOf(mosqueId: string): Promise<string | null>;
  /** Null when the mosque does not exist. */
  mosqueStatus(mosqueId: string): Promise<MosqueAccessStatus | null>;
  /** Null when the circle does not exist. */
  circle(circleId: string): Promise<CircleAccess | null>;
  /**
   * The account was the circle's teacher at the instant, by the circle's teacher history (a
   * handover instant belongs to the new teacher). False for an unknown account or circle.
   */
  wasTeacherOf(accountId: string, circleId: string, at: Date): Promise<boolean>;
  /** Null when the student does not exist. */
  studentPlacement(studentId: string): Promise<StudentPlacement | null>;
  /** The account is a guardian of the student and has not been removed. */
  isActiveGuardian(studentId: string, accountId: string): Promise<boolean>;
  /** Distinct mosques of all the student's enrollments, past and current. */
  enrollmentMosqueIds(studentId: string): Promise<string[]>;
  /**
   * True when the account is not a platform admin and every role it holds lies in the mosque:
   * it manages no other mosque, teaches no circle (archived ones included) of another mosque, and
   * is an active guardian only of students whose currentMosqueId is this mosque.
   */
  accountRolesConfinedToMosque(accountId: string, mosqueId: string): Promise<boolean>;
  /** The account manages a mosque or teaches a circle (deactivated/archived ones included). */
  accountIsStaff(accountId: string): Promise<boolean>;
}

export const ACCESS_READ_PORT = Symbol('ACCESS_READ_PORT');
