import type { OutboxEvent } from '../../../shared/application/notification-outbox.port';

/** An unsent event the dispatcher claimed; `event` is null when its stored payload is unreadable. */
export interface ClaimedOutboxEvent {
  id: string;
  /** Failed sends so far. */
  attempts: number;
  event: OutboxEvent | null;
}

export interface ClaimRequest {
  /** Identifies this claim; outcomes are recorded only while the event's claim is still it. */
  claimToken: string;
  limit: number;
  /** Events with this many failed sends are given up and never claimed again. */
  maxAttempts: number;
  now: Date;
  /** Until then no other dispatcher claims the events; afterwards they are claimable again. */
  leaseUntil: Date;
}

/**
 * The dispatcher's side of the outbox: claiming unsent events and recording each outcome.
 *
 * Every outcome write is fenced by the claim token and releases the claim. It returns false,
 * changing nothing, when the event is no longer claimed by that token (the lease ran out and
 * another dispatcher claimed it), so a late write never overwrites the newer claim.
 */
export interface OutboxQueue {
  /**
   * Atomically claims up to `limit` unsent events (oldest first) with fewer than `maxAttempts`
   * failed sends, no unexpired claim, and no pending backoff (nextAttemptAt in the future).
   * Concurrent callers get disjoint events.
   */
  claim(request: ClaimRequest): Promise<ClaimedOutboxEvent[]>;
  markSent(id: string, claimToken: string, sentAt: Date): Promise<boolean>;
  /** Increments attempts and stores the error; the event is claimable again from `retryAt`. */
  markFailed(id: string, claimToken: string, error: string, retryAt: Date): Promise<boolean>;
  /** Stores the error and sets attempts to `maxAttempts`: the event is never claimed again. */
  giveUp(id: string, claimToken: string, error: string, maxAttempts: number): Promise<boolean>;
  /** Releases the claim on events this dispatcher will not attempt now, unchanged otherwise. */
  release(ids: readonly string[], claimToken: string): Promise<void>;
}

export const OUTBOX_QUEUE = Symbol('OUTBOX_QUEUE');
