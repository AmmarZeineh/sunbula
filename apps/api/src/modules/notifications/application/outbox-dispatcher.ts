import { Inject, Injectable, Logger } from '@nestjs/common';
import type { OutboxEvent } from '../../../shared/application/notification-outbox.port';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { MUSHAF_INDEX, type MushafIndex } from '../../quran';
import { absenceRecordedText, recitationRecordedText } from '../domain/notification-text';
import {
  DEVICE_TOKEN_REPOSITORY,
  type DeviceTokenRepository,
} from './device-token.repository.port';
import { NOTIFICATION_DIRECTORY, type NotificationDirectory } from './notification-directory.port';
import {
  NOTIFICATION_SENDER,
  type NotificationSender,
  type PushMessage,
} from './notification-sender.port';
import { type ClaimedOutboxEvent, OUTBOX_QUEUE, type OutboxQueue } from './outbox-queue.port';

/** Events claimed per tick. */
export const DISPATCH_BATCH_SIZE = 100;
/** Failed sends after which an event is given up. */
export const MAX_SEND_ATTEMPTS = 10;
/**
 * How long a claim keeps other dispatchers off an event. It covers a whole batch of sends;
 * a dispatcher that crashes mid-batch leaves its events to be claimed again once it expires.
 */
export const CLAIM_LEASE_MS = 5 * 60_000;
const MAX_ERROR_LENGTH = 500;

/**
 * Delivers the outbox: each tick claims a batch of unsent events, sends each one to the devices
 * of the student's active guardians, and records the outcome.
 *
 * Delivery is at-least-once. A claim is a lease (see OutboxQueue.claim), so two API instances
 * never send the same event at the same time; but an event is sent again when its dispatcher
 * crashes after sending and before recording it, when the lease runs out before the outcome is
 * recorded, or when a send fails for some devices (the retry goes to all of them).
 */
@Injectable()
export class OutboxDispatcher {
  private readonly logger = new Logger(OutboxDispatcher.name);
  private running: Promise<void> | null = null;

  constructor(
    @Inject(OUTBOX_QUEUE) private readonly queue: OutboxQueue,
    @Inject(NOTIFICATION_DIRECTORY) private readonly directory: NotificationDirectory,
    @Inject(DEVICE_TOKEN_REPOSITORY) private readonly devices: DeviceTokenRepository,
    @Inject(NOTIFICATION_SENDER) private readonly sender: NotificationSender,
    @Inject(MUSHAF_INDEX) private readonly mushaf: MushafIndex,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  /** Dispatches one batch. A call while a batch is running waits for that batch instead. */
  tick(): Promise<void> {
    this.running ??= this.dispatchBatch().finally(() => {
      this.running = null;
    });
    return this.running;
  }

  private async dispatchBatch(): Promise<void> {
    const now = this.clock.now();
    const claimed = await this.queue.claim({
      limit: DISPATCH_BATCH_SIZE,
      maxAttempts: MAX_SEND_ATTEMPTS,
      now,
      leaseUntil: new Date(now.getTime() + CLAIM_LEASE_MS),
    });
    for (const event of claimed) await this.dispatch(event);
  }

  private async dispatch(claimed: ClaimedOutboxEvent): Promise<void> {
    try {
      if (claimed.event === null) throw new Error('UNREADABLE_PAYLOAD');
      await this.deliver(claimed.event);
    } catch (error) {
      await this.queue.markFailed(claimed.id, failureReason(error));
      if (claimed.attempts + 1 >= MAX_SEND_ATTEMPTS) {
        this.logger.warn(
          `Gave up on outbox event ${claimed.id} after ${MAX_SEND_ATTEMPTS} attempts`,
        );
      }
      return;
    }
    await this.queue.markSent(claimed.id, this.clock.now());
  }

  /** Throws when the event should be retried. */
  private async deliver(event: OutboxEvent): Promise<void> {
    const tokens = await this.directory.guardianDeviceTokens(event.payload.studentId);
    if (tokens.length === 0) return;
    const reports = await this.sender.send(tokens, await this.compose(event));

    const unregistered = reports.filter((r) => r.outcome === 'unregistered').map((r) => r.token);
    if (unregistered.length > 0) await this.devices.removeTokens(unregistered);

    const errors = reports.flatMap((r) => (r.outcome === 'failed' ? [r.error] : []));
    if (errors.length > 0) {
      const codes = [...new Set(errors)].join(', ');
      throw new Error(`${errors.length} of ${tokens.length} devices failed: ${codes}`);
    }
  }

  private async compose(event: OutboxEvent): Promise<PushMessage> {
    const studentName = await this.directory.studentName(event.payload.studentId);
    if (studentName === null) throw new Error('STUDENT_NOT_FOUND');

    if (event.type === 'RECITATION_RECORDED') {
      const { from, to, grade, recitationId, studentId } = event.payload;
      const text = recitationRecordedText({
        studentName,
        from: { surahName: this.mushaf.surahNameAr(from.surah), ayah: from.ayah },
        to: { surahName: this.mushaf.surahNameAr(to.surah), ayah: to.ayah },
        grade,
      });
      return { ...text, data: { type: event.type, studentId, recitationId } };
    }

    const { circleId, date, sessionId, studentId } = event.payload;
    const circleName = await this.directory.circleName(circleId);
    if (circleName === null) throw new Error('CIRCLE_NOT_FOUND');
    const text = absenceRecordedText({ studentName, circleName, date });
    return { ...text, data: { type: event.type, studentId, sessionId } };
  }
}

/** The stored reason of a failed send: an error message, never tokens or the message body. */
function failureReason(error: unknown): string {
  const text = error instanceof Error ? error.message : String(error);
  return text.slice(0, MAX_ERROR_LENGTH);
}
