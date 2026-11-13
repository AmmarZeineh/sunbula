import { Inject, Injectable } from '@nestjs/common';
import type { ThrottlerStorage } from '@nestjs/throttler';
import { CLOCK, type Clock } from '../domain/clock';
import { PrismaService } from './prisma/prisma.service';

type ThrottlerStorageRecord = Awaited<ReturnType<ThrottlerStorage['increment']>>;

interface BucketRow {
  hits: number;
  windowEndsAt: Date;
  blockedUntil: Date | null;
}

/**
 * Rate-limit counters in Postgres (table RateLimitBucket), so every API instance and every
 * serverless invocation shares one budget per client; in-memory counters would give each
 * instance a budget of its own.
 *
 * A fixed window per key: the first hit opens a window of `ttl`; each hit inside it counts.
 * The hit that passes `limit` blocks the key for `blockDuration`; while blocked, hits are refused
 * and not counted. A hit after both the window and the block have ended opens a new window.
 * One statement reads and updates the row, so concurrent hits are counted exactly.
 */
@Injectable()
export class PrismaThrottlerStorage implements ThrottlerStorage {
  constructor(
    private readonly prisma: PrismaService,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async increment(
    key: string,
    ttl: number,
    limit: number,
    blockDuration: number,
    throttlerName: string,
  ): Promise<ThrottlerStorageRecord> {
    const now = this.clock.now();
    const windowEnd = new Date(now.getTime() + ttl);
    const blockEnd = new Date(now.getTime() + blockDuration);
    const id = `${throttlerName}:${key}`;

    // Inside ON CONFLICT, "RateLimitBucket" is the existing row. Three cases: still blocked
    // (unchanged), window over (a new window with this hit), otherwise one more hit.
    const [row] = await this.prisma.$queryRaw<BucketRow[]>`
      INSERT INTO "RateLimitBucket" AS b ("key", "hits", "windowEndsAt", "blockedUntil")
      VALUES (${id}, 1, ${windowEnd}, CASE WHEN 1 > ${limit} THEN ${blockEnd}::timestamptz END)
      ON CONFLICT ("key") DO UPDATE SET
        "hits" = CASE
          WHEN b."blockedUntil" > ${now} THEN b."hits"
          WHEN b."windowEndsAt" <= ${now} THEN 1
          ELSE b."hits" + 1 END,
        "windowEndsAt" = CASE
          WHEN b."blockedUntil" > ${now} THEN b."windowEndsAt"
          WHEN b."windowEndsAt" <= ${now} THEN ${windowEnd}
          ELSE b."windowEndsAt" END,
        "blockedUntil" = CASE
          WHEN b."blockedUntil" > ${now} THEN b."blockedUntil"
          WHEN b."windowEndsAt" > ${now} AND b."hits" + 1 > ${limit} THEN ${blockEnd}
          WHEN b."windowEndsAt" <= ${now} AND 1 > ${limit} THEN ${blockEnd}
          ELSE NULL END
      RETURNING "hits", "windowEndsAt", "blockedUntil"`;
    if (!row) throw new Error('Rate limit bucket upsert returned no row');

    await this.deleteExpired(now);

    const isBlocked = row.blockedUntil !== null && row.blockedUntil > now;
    return {
      totalHits: row.hits,
      timeToExpire: secondsUntil(row.windowEndsAt, now),
      isBlocked,
      timeToBlockExpire: isBlocked && row.blockedUntil ? secondsUntil(row.blockedUntil, now) : 0,
    };
  }

  /** Buckets whose window and block have both ended count for nothing: drop them. */
  private async deleteExpired(now: Date): Promise<void> {
    await this.prisma.$executeRaw`
      DELETE FROM "RateLimitBucket"
      WHERE "windowEndsAt" <= ${now} AND ("blockedUntil" IS NULL OR "blockedUntil" <= ${now})`;
  }
}

function secondsUntil(date: Date, now: Date): number {
  return Math.max(0, Math.ceil((date.getTime() - now.getTime()) / 1000));
}
