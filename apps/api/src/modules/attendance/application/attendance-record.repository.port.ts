import type { AttendanceRecord } from '../domain/attendance-record';
import type { SessionKind } from '../domain/session';

/** A student's record with the session it belongs to. */
export interface StudentAttendance {
  record: AttendanceRecord;
  circleId: string;
  /** The session's local date, YYYY-MM-DD. */
  date: string;
  kind: SessionKind;
}

export interface AttendanceRecordRepository {
  /** The session's records, oldest first. */
  listBySession(sessionId: string): Promise<AttendanceRecord[]>;
  /**
   * The student's records of sessions whose local date lies in `month` (YYYY-MM), by session
   * date, then oldest first.
   */
  listByStudentInMonth(studentId: string, month: string): Promise<StudentAttendance[]>;
  /**
   * Inserts or updates (status, updatedAt) the record. A second record for the same (session,
   * student) violates a unique index; callers lock the session and check first.
   */
  save(record: AttendanceRecord): Promise<void>;
}

export const ATTENDANCE_RECORD_REPOSITORY = Symbol('ATTENDANCE_RECORD_REPOSITORY');
