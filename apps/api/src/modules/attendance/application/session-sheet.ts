import type { AttendanceStatus } from '../../../shared/domain/labels.ar';
import type { LocalDate } from '../../../shared/domain/local-date';
import { type Session, type SessionCircle, isScheduledOn } from '../domain/session';
import type { AttendanceRecordRepository } from './attendance-record.repository.port';
import type { AttendanceRoster } from './attendance-roster.port';
import type { SessionRepository } from './session.repository.port';

/** A circle's attendance sheet for one local date (Asia/Damascus). */
export interface SessionSheet {
  date: LocalDate;
  /** The date's weekday is one of the circle's schedule days. */
  scheduled: boolean;
  /** The circle's session on the date, if opened. */
  session: Session | null;
  /** The sheet's students, oldest first; `status` only when recorded in the session. */
  students: { id: string; fullName: string; status?: AttendanceStatus }[];
}

/** Pairs each student with their recorded status, leaving `status` out when there is none. */
export function withStatuses(
  students: readonly { id: string; fullName: string }[],
  statusOf: ReadonlyMap<string, AttendanceStatus>,
): SessionSheet['students'] {
  return students.map(({ id, fullName }) => {
    const status = statusOf.get(id);
    return status === undefined ? { id, fullName } : { id, fullName, status };
  });
}

/** The stores a dated sheet is read from. */
export interface SessionSheetSources {
  sessions: SessionRepository;
  records: AttendanceRecordRepository;
  roster: AttendanceRoster;
}

/**
 * The circle's sheet for a local date: the session if opened, and the students who were in the
 * circle that day as far as the sheet can still change for them: those with a record in the
 * session, and those still ACTIVE in the circle's mosque. The caller authorizes the read.
 */
export async function sessionSheetOn(
  sources: SessionSheetSources,
  circle: SessionCircle,
  date: LocalDate,
): Promise<SessionSheet> {
  const session = await sources.sessions.findByCircleAndDate(circle.id, date.iso);
  const records = session ? await sources.records.listBySession(session.id) : [];
  const statusOf = new Map(records.map((record) => [record.studentId, record.status]));
  const enrolled = await sources.roster.studentsEnrolledOn(circle.id, date);
  const onSheet = enrolled.filter(
    (student) =>
      statusOf.has(student.id) ||
      (student.status === 'ACTIVE' && student.currentMosqueId === circle.mosqueId),
  );
  return {
    date,
    scheduled: isScheduledOn(circle.scheduleDays, date),
    session,
    students: withStatuses(onSheet, statusOf),
  };
}
