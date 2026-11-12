import type { StudentAttendance } from '../application/attendance-record.repository.port';
import type { SessionSheet } from '../application/session-sheet';
import type { SyncAttendanceResult } from '../application/sync-attendance.use-case';
import type { AttendanceRecord } from '../domain/attendance-record';
import type { Session } from '../domain/session';
import type {
  SaveAttendanceResponseDto,
  SessionDto,
  StudentAttendanceEntryDto,
  SyncAttendanceResponseDto,
  TodaySessionResponseDto,
} from './attendance.dto';

export function presentSession(session: Session): SessionDto {
  const props = session.toProps();
  return { ...props, openedAt: props.openedAt.toISOString() };
}

export function presentSessionSheet(sheet: SessionSheet): TodaySessionResponseDto {
  return {
    date: sheet.date.iso,
    scheduled: sheet.scheduled,
    session: sheet.session && presentSession(sheet.session),
    students: sheet.students,
  };
}

function presentRecord(record: AttendanceRecord): SaveAttendanceResponseDto['records'][number] {
  // Field by field: the client id is the offline queue's bookkeeping, not part of the contract.
  const props = record.toProps();
  return {
    id: props.id,
    sessionId: props.sessionId,
    studentId: props.studentId,
    mosqueId: props.mosqueId,
    status: props.status,
    recordedBy: props.recordedBy,
    recordedAt: props.recordedAt.toISOString(),
    updatedAt: props.updatedAt.toISOString(),
  };
}

export function presentSavedAttendance(records: AttendanceRecord[]): SaveAttendanceResponseDto {
  return { records: records.map(presentRecord) };
}

export function presentStudentAttendance(entry: StudentAttendance): StudentAttendanceEntryDto {
  return {
    ...presentRecord(entry.record),
    circleId: entry.circleId,
    date: entry.date,
    kind: entry.kind,
  };
}

export function presentSyncedAttendance(synced: SyncAttendanceResult): SyncAttendanceResponseDto {
  return { ...presentSessionSheet(synced.sheet), results: synced.results };
}
