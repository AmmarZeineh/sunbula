import { Inject, Injectable, type OnModuleDestroy, type OnModuleInit } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';
import { APP_CONFIG, type AppConfig } from '../config';

/**
 * Prisma client bound to DATABASE_URL, read when the service is constructed. Interactive
 * transactions get the configured limits (DB_TX_TIMEOUT_MS, DB_TX_MAX_WAIT_MS) instead of
 * Prisma's 5 s / 2 s defaults, so lock waits under contention do not abort them early.
 */
@Injectable()
export class PrismaService extends PrismaClient implements OnModuleInit, OnModuleDestroy {
  constructor(@Inject(APP_CONFIG) config: AppConfig) {
    super({
      datasources: { db: { url: process.env['DATABASE_URL'] } },
      transactionOptions: {
        timeout: config.dbTransactionTimeoutMs,
        maxWait: config.dbTransactionMaxWaitMs,
      },
    });
  }

  async onModuleInit(): Promise<void> {
    await this.$connect();
  }

  async onModuleDestroy(): Promise<void> {
    await this.$disconnect();
  }
}
