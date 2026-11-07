import type { OutboxEvent } from '../../../shared/application/notification-outbox.port';

/** An unsent event the dispatcher claimed; `event` is null when its stored payload is unreadable. */
export interface ClaimedOutboxEvent {
  id: string;
  /** Failed sends so far. */
  attempts: number;
  event: OutboxEvent | null;
}

export interface ClaimRequest {
  limit: number;
  /** Events with this many failed sends are given up and never claimed again. */
  maxAttempts: number;
  now: Date;
  /** Until then no other dispatcher claims the events; afterwards they are claimable again. */
  leaseUntil: Date;
}

/** The dispatcher's side of the outbox: claiming unsent events and recording each outcome. */
export interface OutboxQueue {
  /**
   * Atomically claims up to `limit` unsent events (oldest first) that have fewer than
   * `maxAttempts` failed sends and no unexpired claim. Concurrent callers get disjoint events.
   */
  claim(request: ClaimRequest): Promise<ClaimedOutboxEvent[]>;
  markSent(id: string, sentAt: Date): Promise<void>;
  /** Increments attempts, stores the error and releases the claim, so a later tick retries. */
  markFailed(id: string, error: string): Promise<void>;
}

export const OUTBOX_QUEUE = Symbol('OUTBOX_QUEUE');
