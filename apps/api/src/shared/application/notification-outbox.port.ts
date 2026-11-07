/** Enqueued when a student is marked ABSENT (a new record, or a correction into ABSENT). */
export interface AbsenceRecordedPayload {
  studentId: string;
  sessionId: string;
  circleId: string;
  /** The session's local date, YYYY-MM-DD (Asia/Damascus). */
  date: string;
}

export type OutboxEvent =
  | { type: 'ABSENCE_RECORDED'; payload: AbsenceRecordedPayload }
  // Task 15 gives this payload its precise type.
  | { type: 'RECITATION_RECORDED'; payload: Record<string, unknown> };

/**
 * Events for the guardians' notifications. Callers enqueue inside the transaction of the write
 * that caused the event, so an event exists exactly when its write committed. Task 17 delivers
 * them; until then a no-op adapter is bound.
 */
export interface NotificationOutbox {
  enqueue(event: OutboxEvent): Promise<void>;
}

export const NOTIFICATION_OUTBOX = Symbol('NOTIFICATION_OUTBOX');
