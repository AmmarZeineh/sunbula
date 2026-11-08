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
  /** The records whose last offline write had one of the client ids. */
  listByClientRecordIds(clientRecordIds: readonly string[]): Promise<AttendanceRecord[]>;
  /**
   * Every client id applied to each of the records: its current clientRecordId and those of the
   * earlier offline writes its revisions keep. Records with none are left out.
   */
  appliedClientRecordIds(recordIds: readonly string[]): Promise<Map<string, Set<string>>>;
  /**
   * Inserts or updates (status, recordedBy, recordedAt, updatedAt, clientRecordId) the record. A second record for the same (session,
   * student) violates a unique index; callers lock the session and check first.
   */
  save(record: AttendanceRecord): Promise<void>;
}

export const ATTENDANCE_RECORD_REPOSITORY = Symbol('ATTENDANCE_RECORD_REPOSITORY');
