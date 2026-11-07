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
    }),
  }),
]);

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
   * claim skips them rather than waiting, and the UPDATE stamps the lease before the locks are
   * released; a later claim then sees the lease and skips the rows too.
   */
  async claim(request: ClaimRequest): Promise<ClaimedOutboxEvent[]> {
    const rows = await this.txHost.tx.$queryRaw<ClaimedRow[]>`
      UPDATE "OutboxEvent" SET "claimedUntil" = ${request.leaseUntil}
      WHERE "id" IN (
        SELECT "id" FROM "OutboxEvent"
        WHERE "sentAt" IS NULL
          AND "attempts" < ${request.maxAttempts}
          AND ("claimedUntil" IS NULL OR "claimedUntil" <= ${request.now})
        ORDER BY "createdAt", "id"
        LIMIT ${request.limit}
        FOR UPDATE SKIP LOCKED
      )
      RETURNING "id", "type"::text AS "type", "payload", "attempts", "createdAt"`;
    return rows
      .sort((a, b) => a.createdAt.getTime() - b.createdAt.getTime() || a.id.localeCompare(b.id))
      .map((row) => {
        const parsed = storedEvent.safeParse({ type: row.type, payload: row.payload });
        return { id: row.id, attempts: row.attempts, event: parsed.success ? parsed.data : null };
      });
  }

  async markSent(id: string, sentAt: Date): Promise<void> {
    await this.txHost.tx.outboxEvent.update({
      where: { id },
      data: { sentAt, claimedUntil: null },
    });
  }

  async markFailed(id: string, error: string): Promise<void> {
    await this.txHost.tx.outboxEvent.update({
      where: { id },
      data: { attempts: { increment: 1 }, lastError: error, claimedUntil: null },
    });
  }
}
