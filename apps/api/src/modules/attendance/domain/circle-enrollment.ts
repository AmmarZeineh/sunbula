import { LocalDate } from '../../../shared/domain/local-date';

/** One stay of a student in a circle, with the student's current status and mosque. */
export interface CircleEnrollment {
  studentId: string;
  studentStatus: 'ACTIVE' | 'INACTIVE';
  /** The student's mosque now (the last one when INACTIVE); null only for hand-edited rows. */
  studentCurrentMosqueId: string | null;
  startedAt: Date;
  endedAt: Date | null;
}

/**
 * Whether the stay includes the local date: it started on or before it and had not ended
 * before it (the start and end days both count, in Asia/Damascus).
 */
export function enrollmentCovers(enrollment: CircleEnrollment, date: LocalDate): boolean {
  if (LocalDate.ofInstant(enrollment.startedAt).isAfter(date)) return false;
  return enrollment.endedAt === null || !LocalDate.ofInstant(enrollment.endedAt).isBefore(date);
}

/**
 * Whether the stay includes the instant: it started at or before it and had not ended by it
 * (the end is exclusive, as a move's end is the next stay's start).
 */
export function enrollmentCoversAt(enrollment: CircleEnrollment, at: Date): boolean {
  if (enrollment.startedAt.getTime() > at.getTime()) return false;
  return enrollment.endedAt === null || at.getTime() < enrollment.endedAt.getTime();
}
