import type { Session } from '../domain/session';

export interface SessionRepository {
  findById(id: string): Promise<Session | null>;
  /**
   * Like findById, but locks the session row (SELECT ... FOR UPDATE) until the surrounding
   * transaction ends, so attendance saves of one session run one after another.
   */
  findByIdForUpdate(id: string): Promise<Session | null>;
  /** The circle's session on the local date (YYYY-MM-DD), if opened. */
  findByCircleAndDate(circleId: string, date: string): Promise<Session | null>;
  /** The circle's sessions dated from `from` to `to` (YYYY-MM-DD, both included), oldest first. */
  listByCircleBetween(circleId: string, from: string, to: string): Promise<Session[]>;
  /**
   * Inserts a new session. A second one for the same (circleId, date) violates a unique index;
   * callers lock the circle and look it up first.
   */
  save(session: Session): Promise<void>;
}

export const SESSION_REPOSITORY = Symbol('SESSION_REPOSITORY');
