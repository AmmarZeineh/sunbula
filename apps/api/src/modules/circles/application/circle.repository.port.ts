import type { Circle } from '../domain/circle';

/** A circle the account teaches, with its mosque's name, as needed for the TEACHER role. */
export interface TaughtCircle {
  circleId: string;
  circleName: string;
  mosqueId: string;
  mosqueName: string;
}

export interface CircleRepository {
  findById(id: string): Promise<Circle | null>;
  /** The mosque's circles, oldest first; archived ones only when asked for. */
  listByMosque(mosqueId: string, options: { includeArchived: boolean }): Promise<Circle[]>;
  /** Active circles in active mosques whose current teacher is the account, oldest first. */
  listActiveTaughtBy(accountId: string): Promise<TaughtCircle[]>;
  /** Whether any ACTIVE student is currently placed in the circle. */
  hasActiveStudents(circleId: string): Promise<boolean>;
  /** Inserts a new circle or updates an existing one. */
  save(circle: Circle): Promise<void>;
}

export const CIRCLE_REPOSITORY = Symbol('CIRCLE_REPOSITORY');
