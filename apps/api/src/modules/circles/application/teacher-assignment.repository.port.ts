import type { TeacherAssignment } from '../domain/teacher-assignment';

/** The history of who taught each circle (see TeacherAssignment). */
export interface TeacherAssignmentRepository {
  /** The circle's open assignment (its current teacher's), if any. */
  findOpen(circleId: string): Promise<TeacherAssignment | null>;
  /**
   * Inserts a new assignment or updates (endedAt) an existing one. A second open assignment of
   * a circle violates a partial unique index; callers lock the circle and end the open one
   * first.
   */
  save(assignment: TeacherAssignment): Promise<void>;
}

export const TEACHER_ASSIGNMENT_REPOSITORY = Symbol('TEACHER_ASSIGNMENT_REPOSITORY');
