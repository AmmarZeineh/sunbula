import { LocalDate } from '../../../shared/domain/local-date';

/** One stay of a student in a circle, with the student's current status. */
export interface CircleEnrollment {
  studentId: string;
  studentStatus: 'ACTIVE' | 'INACTIVE';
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
