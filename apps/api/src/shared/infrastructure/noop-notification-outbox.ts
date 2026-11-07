import { Injectable } from '@nestjs/common';
import type { NotificationOutbox, OutboxEvent } from '../application/notification-outbox.port';

/** Bound until Task 17 adds the persistent outbox: accepts every event and drops it. */
@Injectable()
export class NoopNotificationOutbox implements NotificationOutbox {
  async enqueue(_event: OutboxEvent): Promise<void> {
    // Intentionally empty.
  }
}
