import { Inject, Injectable, Logger } from '@nestjs/common';
import type { OutboxEvent } from '../../../shared/application/notification-outbox.port';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { newId } from '../../../shared/domain/ids';
import { LocalDate } from '../../../shared/domain/local-date';
import { MUSHAF_INDEX, type MushafIndex } from '../../quran';
import { absenceRecordedText, recitationRecordedText } from '../domain/notification-text';
import { retryDelayMs } from '../domain/retry-backoff';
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
 * How long a claim keeps other dispatchers off its events. A dispatcher that crashes mid-batch
 * leaves its events to be claimed again once it expires.
 */
export const CLAIM_LEASE_MS = 5 * 60_000;
/**
 * No send starts when less than this is left of the claim's lease: the remaining events are
 * released for the next claim instead. It must exceed the longest send, so every send ends
 * before the lease does; firebase-admin's worst case (a 15 s timeout, retried 4 times with
 * backoff) is about 80 s.
 */
export const SEND_TIME_BUDGET_MS = 2 * 60_000;
const MAX_ERROR_LENGTH = 500;

/** A failure a retry cannot fix: the event is given up at once. */
class PermanentDeliveryError extends Error {}

/**
 * Delivers the outbox: each tick claims a batch of unsent events, sends each one to the devices
 * of the student's active guardians, and records the outcome.
 *
 * No two dispatchers (API instances) send an event at the same time: a claim is a lease, no
 * send starts within SEND_TIME_BUDGET_MS of its end, and outcomes are recorded only while the
 * claim is still this dispatcher's (OutboxQueue fencing).
 *
 * Delivery is at-least-once: an event is sent again when its dispatcher crashes after sending
 * and before recording the outcome, when a send outlives the budget and another dispatcher
 * claims it meanwhile, or when a send fails for some devices (the retry goes to all of them).
 * A failed event is retried after an exponential backoff (retryDelayMs).
 */
@Injectable()
export class OutboxDispatcher {
  private readonly logger = new Logger(OutboxDispatcher.name);
  private running: Promise<void> | null = null;
  private draining = false;

  constructor(
    @Inject(OUTBOX_QUEUE) private readonly queue: OutboxQueue,
    @Inject(NOTIFICATION_DIRECTORY) private readonly directory: NotificationDirectory,
    @Inject(DEVICE_TOKEN_REPOSITORY) private readonly devices: DeviceTokenRepository,
    @Inject(NOTIFICATION_SENDER) private readonly sender: NotificationSender,
    @Inject(MUSHAF_INDEX) private readonly mushaf: MushafIndex,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  /**
   * Dispatches one batch. A call while a batch is running waits for that batch instead; a call
   * after drain() does nothing.
   */
  tick(): Promise<void> {
    if (this.draining) return Promise.resolve();
    this.running ??= this.dispatchBatch().finally(() => {
      this.running = null;
    });
    return this.running;
  }

  /**
   * Graceful shutdown: the running batch finishes the send in flight and records it, releases
   * the events it has not started, and no batch starts afterwards. Never rejects.
   */
  async drain(): Promise<void> {
    this.draining = true;
    await this.running?.catch(() => undefined);
  }

  private async dispatchBatch(): Promise<void> {
    const claimToken = newId();
    const now = this.clock.now();
    const leaseUntil = new Date(now.getTime() + CLAIM_LEASE_MS);
    const claimed = await this.queue.claim({
      claimToken,
      limit: DISPATCH_BATCH_SIZE,
      maxAttempts: MAX_SEND_ATTEMPTS,
      now,
      leaseUntil,
    });
    const lastStart = leaseUntil.getTime() - SEND_TIME_BUDGET_MS;
    for (const [i, event] of claimed.entries()) {
      if (this.draining || this.clock.now().getTime() >= lastStart) {
        await this.queue.release(
          claimed.slice(i).map((c) => c.id),
          claimToken,
        );
        return;
      }
      await this.dispatch(event, claimToken);
    }
  }

  private async dispatch(claimed: ClaimedOutboxEvent, claimToken: string): Promise<void> {
    let failure: { error: unknown } | null = null;
    try {
      if (claimed.event === null) throw new PermanentDeliveryError('UNREADABLE_PAYLOAD');
      await this.deliver(claimed.event);
    } catch (error) {
      failure = { error };
    }
    const recorded = failure
      ? await this.recordFailure(claimed, claimToken, failure.error)
      : await this.queue.markSent(claimed.id, claimToken, this.clock.now());
    if (!recorded) {
      this.logger.warn(
        `Outbox event ${claimed.id} was claimed by another dispatcher before its outcome was recorded`,
      );
    }
  }

  private async recordFailure(
    claimed: ClaimedOutboxEvent,
    claimToken: string,
    error: unknown,
  ): Promise<boolean> {
    const reason = failureReason(error);
    const failures = claimed.attempts + 1;
    if (error instanceof PermanentDeliveryError || failures >= MAX_SEND_ATTEMPTS) {
      const recorded = await this.queue.giveUp(claimed.id, claimToken, reason, MAX_SEND_ATTEMPTS);
      if (recorded) {
        const attempts = failures === 1 ? '1 attempt' : `${failures} attempts`;
        this.logger.warn(`Gave up on outbox event ${claimed.id} after ${attempts}: ${reason}`);
      }
      return recorded;
    }
    const retryAt = new Date(this.clock.now().getTime() + retryDelayMs(failures));
    return this.queue.markFailed(claimed.id, claimToken, reason, retryAt);
  }

  /** Throws when the event failed; a PermanentDeliveryError when a retry cannot help. */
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

  /**
   * The student's current name and gender are read now, at send time; the class date comes
   * from the event and is named "اليوم" when it is today in Damascus at the time of sending.
   */
  private async compose(event: OutboxEvent): Promise<PushMessage> {
    const student = await this.directory.student(event.payload.studentId);
    if (student === null) throw new PermanentDeliveryError('STUDENT_NOT_FOUND');
    const named = {
      studentName: student.fullName,
      gender: student.gender,
      date: event.payload.date,
      today: LocalDate.today(this.clock).iso,
    };

    if (event.type === 'RECITATION_RECORDED') {
      const { from, to, grade, recitationId, studentId } = event.payload;
      const text = recitationRecordedText({
        ...named,
        from: { surahName: this.mushaf.surahNameAr(from.surah), ayah: from.ayah },
        to: { surahName: this.mushaf.surahNameAr(to.surah), ayah: to.ayah },
        grade,
      });
      return { ...text, data: { type: event.type, studentId, recitationId } };
    }

    const { circleId, sessionId, studentId } = event.payload;
    const circleName = await this.directory.circleName(circleId);
    if (circleName === null) throw new PermanentDeliveryError('CIRCLE_NOT_FOUND');
    const text = absenceRecordedText({ ...named, circleName });
    return { ...text, data: { type: event.type, studentId, sessionId } };
  }
}

/** The stored reason of a failed send: an error message, never tokens or the message body. */
function failureReason(error: unknown): string {
  const text = error instanceof Error ? error.message : String(error);
  return text.slice(0, MAX_ERROR_LENGTH);
}
