import { Global, Module } from '@nestjs/common';
import { NOTIFICATION_OUTBOX } from '../application/notification-outbox.port';
import { NoopNotificationOutbox } from './noop-notification-outbox';

/** The NotificationOutbox every writing module enqueues to (a no-op until Task 17). */
@Global()
@Module({
  providers: [{ provide: NOTIFICATION_OUTBOX, useClass: NoopNotificationOutbox }],
  exports: [NOTIFICATION_OUTBOX],
})
export class NotificationOutboxModule {}
