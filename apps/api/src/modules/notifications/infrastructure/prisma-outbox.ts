import { Inject, Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { Prisma } from '@prisma/client';
import { z } from 'zod';
import type {
  NotificationOutbox,
  OutboxEvent,
} from '../../../shared/application/notification-outbox.port';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { newId } from '../../../shared/domain/ids';
import { LocalDate } from '../../../shared/domain/local-date';
import type {
  ClaimRequest,
  ClaimedOutboxEvent,
  OutboxQueue,
} from '../application/outbox-queue.port';

const ayahRef = z.object({ surah: z.number().int(), ayah: z.number().int() });

/** What enqueue stores; read back to type the claimed events. */
const storedEvent = z.discriminatedUnion('type', [
  z.object({
    type: z.literal('ABSENCE_RECORDED'),
    payload: z.object({
      studentId: z.string(),
      sessionId: z.string(),
      circleId: z.string(),
      date: z.string(),
    }),
  }),
  z.object({
    type: z.literal('RECITATION_RECORDED'),
    payload: z.object({
      recitationId: z.string(),
      studentId: z.string(),
      circleId: z.string(),
      from: ayahRef,
      to: ayahRef,
      grade: z.enum(['EXCELLENT', 'VERY_GOOD', 'GOOD', 'REPEAT']),
      /** Absent from events enqueued before it was recorded: see withRecitationDate. */
      date: z.string().optional(),
    }),
  }),
]);

type StoredEvent = z.infer<typeof storedEvent>;

/**
 * A recitation event enqueued before its payload carried the class date was enqueued in the
 * same transaction as the live recitation, so the day it was enqueued is that date.
 */
function withRecitationDate(stored: StoredEvent, createdAt: Date): OutboxEvent {
  if (stored.type === 'ABSENCE_RECORDED') return stored;
  const date = stored.payload.date ?? LocalDate.ofInstant(createdAt).iso;
  return { type: stored.type, payload: { ...stored.payload, date } };
}

interface ClaimedRow {
  id: string;
  type: string;
  payload: unknown;
  attempts: number;
  createdAt: Date;
}

/**
 * The OutboxEvent table. enqueue writes through the ambient transaction, so the event commits
 * or rolls back with the business write that caused it.
 */
@Injectable()
export class PrismaOutbox implements NotificationOutbox, OutboxQueue {
  constructor(
    private readonly txHost: TransactionHost<TransactionalAdapterPrisma>,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async enqueue(event: OutboxEvent): Promise<void> {
    await this.txHost.tx.outboxEvent.create({
      data: {
        id: newId(),
        type: event.type,
        payload: event.payload as unknown as Prisma.InputJsonObject,
        createdAt: this.clock.now(),
      },
    });
  }

  /**
   * One statement: the subquery locks the claimable rows with SKIP LOCKED, so a concurrent
   * claim skips them rather than waiting, and the UPDATE stamps the claim before the locks are
   * released; a later claim then sees the unexpired lease and skips the rows too.
   */
  async claim(request: ClaimRequest): Promise<ClaimedOutboxEvent[]> {
    const rows = await this.txHost.tx.$queryRaw<ClaimedRow[]>`
      UPDATE "OutboxEvent"
      SET "claimToken" = ${request.claimToken}::uuid, "claimedUntil" = ${request.leaseUntil}
      WHERE "id" IN (
        SELECT "id" FROM "OutboxEvent"
        WHERE "sentAt" IS NULL
          AND "attempts" < ${request.maxAttempts}
          AND ("claimedUntil" IS NULL OR "claimedUntil" <= ${request.now})
          AND ("nextAttemptAt" IS NULL OR "nextAttemptAt" <= ${request.now})
        ORDER BY "createdAt", "id"
        LIMIT ${request.limit}
        FOR UPDATE SKIP LOCKED
      )
      RETURNING "id", "type"::text AS "type", "payload", "attempts", "createdAt"`;
    return rows
      .sort((a, b) => a.createdAt.getTime() - b.createdAt.getTime() || a.id.localeCompare(b.id))
      .map((row) => {
        const parsed = storedEvent.safeParse({ type: row.type, payload: row.payload });
        return {
          id: row.id,
          attempts: row.attempts,
          event: parsed.success ? withRecitationDate(parsed.data, row.createdAt) : null,
        };
      });
  }

  markSent(id: string, claimToken: string, sentAt: Date): Promise<boolean> {
    return this.settle(id, claimToken, { sentAt });
  }

  markFailed(id: string, claimToken: string, error: string, retryAt: Date): Promise<boolean> {
    return this.settle(id, claimToken, {
      attempts: { increment: 1 },
      lastError: error,
      nextAttemptAt: retryAt,
    });
  }

  giveUp(id: string, claimToken: string, error: string, maxAttempts: number): Promise<boolean> {
    return this.settle(id, claimToken, { attempts: maxAttempts, lastError: error });
  }

  async release(ids: readonly string[], claimToken: string): Promise<void> {
    if (ids.length === 0) return;
    await this.txHost.tx.outboxEvent.updateMany({
      where: { id: { in: [...ids] }, claimToken },
      data: { claimToken: null, claimedUntil: null },
    });
  }

  /** Applies the outcome and releases the claim, only while the row is claimed by the token. */
  private async settle(
    id: string,
    claimToken: string,
    outcome: Prisma.OutboxEventUpdateManyMutationInput,
  ): Promise<boolean> {
    const { count } = await this.txHost.tx.outboxEvent.updateMany({
      where: { id, claimToken },
      data: { ...outcome, claimToken: null, claimedUntil: null },
    });
    return count === 1;
  }
}
