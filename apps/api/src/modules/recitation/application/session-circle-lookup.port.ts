/** Read model over the attendance module's sessions: which circle a session belongs to. */
export interface SessionCircleLookup {
  /** The session's circle; null for an unknown session. */
  circleOf(sessionId: string): Promise<string | null>;
}

export const SESSION_CIRCLE_LOOKUP = Symbol('SESSION_CIRCLE_LOOKUP');
