import type { AttendanceStatus } from '../../../shared/domain/labels.ar';
import type { LocalDate } from '../../../shared/domain/local-date';
import type { Session } from '../domain/session';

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
