import type { Circle } from '../domain/circle';

/** A circle the account teaches, with its mosque's name, as needed for the TEACHER role. */
export interface TaughtCircle {
  circleId: string;
  circleName: string;
  mosqueId: string;
  mosqueName: string;
  /** The circle's current weekdays, 0=Sunday..6=Saturday, ascending. */
  scheduleDays: number[];
}

export interface CircleRepository {
  findById(id: string): Promise<Circle | null>;
  /**
   * Like findById, but locks the circle row (SELECT ... FOR NO KEY UPDATE) until the surrounding
   * transaction ends. Circle writes and placing a student in a circle (create, move) load
   * through it, so archiving cannot race a student into the circle (CIRCLE_HAS_STUDENTS).
   * Inserts of rows that reference the circle do not wait for it.
   */
  findByIdForUpdate(id: string): Promise<Circle | null>;
  /** The mosque's circles, oldest first; archived ones only when asked for. */
  listByMosque(mosqueId: string, options: { includeArchived: boolean }): Promise<Circle[]>;
  /**
   * Active circles in active mosques whose current teacher is the account, oldest first, read
   * without a query per circle.
   */
  listActiveTaughtBy(accountId: string): Promise<TaughtCircle[]>;
  /** Whether any ACTIVE student is currently placed in the circle. */
  hasActiveStudents(circleId: string): Promise<boolean>;
  /** Inserts a new circle or updates an existing one. */
  save(circle: Circle): Promise<void>;
}

export const CIRCLE_REPOSITORY = Symbol('CIRCLE_REPOSITORY');
