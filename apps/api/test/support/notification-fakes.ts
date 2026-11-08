import type {
  DeviceRegistration,
  DeviceTokenRepository,
} from '../../src/modules/notifications/application/device-token.repository.port';
import type {
  NotificationDirectory,
  NotifiedStudent,
} from '../../src/modules/notifications/application/notification-directory.port';
import type {
  DeliveryReport,
  NotificationSender,
  PushMessage,
} from '../../src/modules/notifications/application/notification-sender.port';
import type {
  ClaimRequest,
  ClaimedOutboxEvent,
  OutboxQueue,
} from '../../src/modules/notifications/application/outbox-queue.port';
import type { OutboxEvent } from '../../src/shared/application/notification-outbox.port';
import { newId } from '../../src/shared/domain/ids';

export interface OutboxRow {
  id: string;
  event: OutboxEvent | null;
  createdAt: Date;
  sentAt: Date | null;
  attempts: number;
  lastError: string | null;
  claimToken: string | null;
  claimedUntil: Date | null;
  nextAttemptAt: Date | null;
}

/** In-memory OutboxQueue with the claim and fencing semantics of the Prisma adapter. */
export class InMemoryOutboxQueue implements OutboxQueue {
  readonly rows: OutboxRow[] = [];

  add(event: OutboxEvent | null, createdAt: Date): OutboxRow {
    const row: OutboxRow = {
      id: newId(),
      event,
      createdAt,
      sentAt: null,
      attempts: 0,
      lastError: null,
      claimToken: null,
      claimedUntil: null,
      nextAttemptAt: null,
    };
    this.rows.push(row);
    return row;
  }

  async claim(request: ClaimRequest): Promise<ClaimedOutboxEvent[]> {
    const claimable = this.rows
      .filter(
        (r) =>
          r.sentAt === null &&
          r.attempts < request.maxAttempts &&
          (r.claimedUntil === null || r.claimedUntil <= request.now) &&
          (r.nextAttemptAt === null || r.nextAttemptAt <= request.now),
      )
      .sort((a, b) => a.createdAt.getTime() - b.createdAt.getTime() || a.id.localeCompare(b.id))
      .slice(0, request.limit);
    for (const row of claimable) {
      row.claimToken = request.claimToken;
      row.claimedUntil = request.leaseUntil;
    }
    return claimable.map((r) => ({ id: r.id, attempts: r.attempts, event: r.event }));
  }

  async markSent(id: string, claimToken: string, sentAt: Date): Promise<boolean> {
    return this.settle(id, claimToken, (row) => {
      row.sentAt = sentAt;
    });
  }

  async markFailed(id: string, claimToken: string, error: string, retryAt: Date): Promise<boolean> {
    return this.settle(id, claimToken, (row) => {
      row.attempts += 1;
      row.lastError = error;
      row.nextAttemptAt = retryAt;
    });
  }

  async giveUp(
    id: string,
    claimToken: string,
    error: string,
    maxAttempts: number,
  ): Promise<boolean> {
    return this.settle(id, claimToken, (row) => {
      row.attempts = maxAttempts;
      row.lastError = error;
    });
  }

  async release(ids: readonly string[], claimToken: string): Promise<void> {
    for (const id of ids) this.settle(id, claimToken, () => undefined);
  }

  /** Applies the change and releases the claim, only while the row is claimed by the token. */
  private settle(id: string, claimToken: string, change: (row: OutboxRow) => void): boolean {
    const row = this.rows.find((r) => r.id === id);
    if (!row) throw new Error(`no outbox row ${id}`);
    if (row.claimToken !== claimToken) return false;
    change(row);
    row.claimToken = null;
    row.claimedUntil = null;
    return true;
  }
}

/** In-memory DeviceTokenRepository: one row per token. */
export class InMemoryDeviceTokens implements DeviceTokenRepository {
  readonly rows = new Map<string, DeviceRegistration>();

  async register(registration: DeviceRegistration): Promise<void> {
    this.rows.set(registration.token, { ...registration });
  }

  async removeOwned(accountId: string, token: string): Promise<void> {
    if (this.rows.get(token)?.accountId === accountId) this.rows.delete(token);
  }

  async removeTokens(tokens: readonly string[]): Promise<void> {
    for (const token of tokens) this.rows.delete(token);
  }
}

/** NotificationDirectory over explicit students, circles, guardianships and the device fake. */
export class FakeNotificationDirectory implements NotificationDirectory {
  readonly students = new Map<string, NotifiedStudent>();
  readonly circles = new Map<string, string>();
  readonly guardianships: { studentId: string; accountId: string; removed: boolean }[] = [];

  constructor(private readonly devices: InMemoryDeviceTokens) {}

  async student(studentId: string): Promise<NotifiedStudent | null> {
    return this.students.get(studentId) ?? null;
  }

  async circleName(circleId: string): Promise<string | null> {
    return this.circles.get(circleId) ?? null;
  }

  async guardianDeviceTokens(studentId: string): Promise<string[]> {
    const guardians = new Set(
      this.guardianships
        .filter((g) => g.studentId === studentId && !g.removed)
        .map((g) => g.accountId),
    );
    return [...this.devices.rows.values()]
      .filter((d) => guardians.has(d.accountId))
      .map((d) => d.token);
  }
}

/**
 * Records every send. Tokens in `unregistered` / `failing` get those outcomes; `failWith` makes
 * the next sends throw (a network error) until cleared.
 */
export class FakeNotificationSender implements NotificationSender {
  readonly sent: { tokens: string[]; message: PushMessage }[] = [];
  readonly unregistered = new Set<string>();
  readonly failing = new Set<string>();
  failWith: Error | null = null;
  /** Runs while each send is in flight (e.g. to advance a clock or start another dispatcher). */
  duringSend: ((message: PushMessage) => Promise<void>) | null = null;

  async send(tokens: readonly string[], message: PushMessage): Promise<DeliveryReport[]> {
    if (this.failWith) throw this.failWith;
    await this.duringSend?.(message);
    this.sent.push({ tokens: [...tokens], message });
    return tokens.map((token): DeliveryReport => {
      if (this.unregistered.has(token)) return { token, outcome: 'unregistered' };
      if (this.failing.has(token)) {
        return { token, outcome: 'failed', error: 'messaging/internal-error' };
      }
      return { token, outcome: 'delivered' };
    });
  }

  /** The tokens that received a message, one entry per (message, token). */
  deliveries(): string[] {
    return this.sent.flatMap((s) => s.tokens);
  }
}
