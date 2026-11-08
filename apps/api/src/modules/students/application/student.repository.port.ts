import type { Student } from '../domain/student';

export interface StudentRepository {
  /** The student with its open enrollment (if any). */
  findById(id: string): Promise<Student | null>;
  /**
   * Like findById, but locks the student row (SELECT ... FOR UPDATE) until the surrounding
   * transaction ends. Every student and guardian write loads through it, so concurrent writes
   * to one student run one after another on fresh state.
   */
  findByIdForUpdate(id: string): Promise<Student | null>;
  /** Students currently in the circle (so ACTIVE ones), oldest first. */
  listByCircle(circleId: string): Promise<Student[]>;
  /** Students whose current (or, when deactivated, last) mosque it is, oldest first. */
  listByMosque(mosqueId: string): Promise<Student[]>;
  /** Upserts the student, then writes its enrollment changes in order (ended before opened). */
  save(student: Student): Promise<void>;
}

export const STUDENT_REPOSITORY = Symbol('STUDENT_REPOSITORY');
