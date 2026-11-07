import {
  Inject,
  Injectable,
  Logger,
  type OnApplicationBootstrap,
  type OnModuleDestroy,
} from '@nestjs/common';
import { SchedulerRegistry } from '@nestjs/schedule';
import { APP_CONFIG, type AppConfig } from '../../../shared/infrastructure/config';
import { OutboxDispatcher } from '../application/outbox-dispatcher';

export const OUTBOX_DISPATCH_INTERVAL_MS = 10_000;
const INTERVAL_NAME = 'outbox-dispatch';

/**
 * Ticks the OutboxDispatcher every 10 seconds unless OUTBOX_DISPATCH_ENABLED is false. Every
 * API instance may run it: claims keep instances off each other's events.
 *
 * On shutdown it stops the interval and drains the dispatcher (the send in flight is finished
 * and recorded, the rest of the batch released). That happens in onModuleDestroy rather than
 * onApplicationShutdown: Nest destroys modules in reverse init order, so this runs before the
 * global PrismaModule disconnects, and the drain can still record outcomes.
 */
@Injectable()
export class OutboxDispatchScheduler implements OnApplicationBootstrap, OnModuleDestroy {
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

  async onModuleDestroy(): Promise<void> {
    if (this.registry.doesExist('interval', INTERVAL_NAME)) {
      this.registry.deleteInterval(INTERVAL_NAME);
    }
    await this.dispatcher.drain();
  }
}
