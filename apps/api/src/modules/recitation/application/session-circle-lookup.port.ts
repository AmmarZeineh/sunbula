/** A session's circle and local date (YYYY-MM-DD, Asia/Damascus). */
export interface SessionRef {
  circleId: string;
  date: string;
}

/** Read model over the attendance module's sessions: circles and dates of sessions. */
export interface SessionCircleLookup {
  /** The session's circle and date; null for an unknown session. */
  sessionRef(sessionId: string): Promise<SessionRef | null>;
  /** The id of the circle's session on the local date (YYYY-MM-DD); null if none was opened. */
  sessionOn(circleId: string, date: string): Promise<string | null>;
}

export const SESSION_CIRCLE_LOOKUP = Symbol('SESSION_CIRCLE_LOOKUP');
