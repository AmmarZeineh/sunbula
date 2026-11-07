import { Inject, Injectable, Logger, type OnApplicationBootstrap } from '@nestjs/common';
import { SchedulerRegistry } from '@nestjs/schedule';
import { APP_CONFIG, type AppConfig } from '../../../shared/infrastructure/config';
import { OutboxDispatcher } from '../application/outbox-dispatcher';

export const OUTBOX_DISPATCH_INTERVAL_MS = 10_000;
const INTERVAL_NAME = 'outbox-dispatch';

/**
 * Ticks the OutboxDispatcher every 10 seconds unless OUTBOX_DISPATCH_ENABLED is false. Every
 * API instance may run it: claims keep instances off each other's events. The interval is
 * registered with the SchedulerRegistry, which clears it on shutdown.
 */
@Injectable()
export class OutboxDispatchScheduler implements OnApplicationBootstrap {
  private readonly logger = new Logger(OutboxDispatchScheduler.name);

  constructor(
    private readonly registry: SchedulerRegistry,
    private readonly dispatcher: OutboxDispatcher,
    @Inject(APP_CONFIG) private readonly config: AppConfig,
  ) {}

  onApplicationBootstrap(): void {
    if (!this.config.outboxDispatchEnabled) return;
    const handle = setInterval(() => {
      this.dispatcher.tick().catch((error: unknown) => {
        this.logger.error(
          `Outbox dispatch failed: ${error instanceof Error ? error.message : String(error)}`,
        );
      });
    }, OUTBOX_DISPATCH_INTERVAL_MS);
    this.registry.addInterval(INTERVAL_NAME, handle);
  }
}
