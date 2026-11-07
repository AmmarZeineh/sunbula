import type { StudentAttendance } from '../application/attendance-record.repository.port';
import type { TodaySession } from '../application/get-today-session.use-case';
import type { AttendanceRecord } from '../domain/attendance-record';
import type { Session } from '../domain/session';
import type {
  SaveAttendanceResponseDto,
  SessionDto,
  StudentAttendanceEntryDto,
  TodaySessionResponseDto,
} from './attendance.dto';

export function presentSession(session: Session): SessionDto {
  const props = session.toProps();
  return { ...props, openedAt: props.openedAt.toISOString() };
}

export function presentTodaySession(today: TodaySession): TodaySessionResponseDto {
  return {
    date: today.date.iso,
    scheduled: today.scheduled,
    session: today.session && presentSession(today.session),
    students: today.students,
  };
}

function presentRecord(record: AttendanceRecord): SaveAttendanceResponseDto['records'][number] {
  const props = record.toProps();
  return {
    ...props,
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
