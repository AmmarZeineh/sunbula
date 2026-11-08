import type { Grade } from '../domain/labels.ar';

/** Enqueued when a student is marked ABSENT (a new record, or a correction into ABSENT). */
export interface AbsenceRecordedPayload {
  studentId: string;
  sessionId: string;
  circleId: string;
  /** The session's local date, YYYY-MM-DD (Asia/Damascus). */
  date: string;
}

/** Enqueued when a recitation is recorded (never for a correction). */
export interface RecitationRecordedPayload {
  recitationId: string;
  studentId: string;
  circleId: string;
  from: { surah: number; ayah: number };
  to: { surah: number; ayah: number };
  grade: Grade;
  /**
   * The local date (YYYY-MM-DD, Asia/Damascus) of the class it was recited in: the session's
   * date for one sent later with a sessionDate, else the day it was recorded.
   */
  date: string;
}

export type OutboxEvent =
  | { type: 'ABSENCE_RECORDED'; payload: AbsenceRecordedPayload }
  | { type: 'RECITATION_RECORDED'; payload: RecitationRecordedPayload };

/**
 * Events for the guardians' notifications. Callers enqueue inside the transaction of the write
 * that caused the event, so an event exists exactly when its write committed. The
 * notifications module binds it (an OutboxEvent row) and delivers the events.
 */
export interface NotificationOutbox {
  enqueue(event: OutboxEvent): Promise<void>;
}

export const NOTIFICATION_OUTBOX = Symbol('NOTIFICATION_OUTBOX');
