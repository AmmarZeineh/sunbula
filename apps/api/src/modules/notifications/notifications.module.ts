import { Global, Module } from '@nestjs/common';
import { ScheduleModule } from '@nestjs/schedule';
import { NOTIFICATION_OUTBOX } from '../../shared/application/notification-outbox.port';
import { DEVICE_TOKEN_REPOSITORY } from './application/device-token.repository.port';
import { NOTIFICATION_DIRECTORY } from './application/notification-directory.port';
import { OutboxDispatcher } from './application/outbox-dispatcher';
import { OUTBOX_QUEUE } from './application/outbox-queue.port';
import { RegisterDeviceUseCase } from './application/register-device';
import { UnregisterDeviceUseCase } from './application/unregister-device';
import { notificationSenderProvider } from './infrastructure/notification-sender.provider';
import { OutboxDispatchScheduler } from './infrastructure/outbox-dispatch.scheduler';
import { PrismaDeviceTokenRepository } from './infrastructure/prisma-device-token.repository';
import { PrismaNotificationDirectory } from './infrastructure/prisma-notification-directory';
import { PrismaOutbox } from './infrastructure/prisma-outbox';
import { DevicesController } from './presentation/devices.controller';
import { OutboxDispatchController } from './presentation/outbox-dispatch.controller';

/**
 * Guardians' push notifications. Global: it binds the NotificationOutbox port that attendance
 * and recitation enqueue to, in the transaction of their writes.
 */
@Global()
@Module({
  imports: [ScheduleModule.forRoot()],
  controllers: [DevicesController, OutboxDispatchController],
  providers: [
    PrismaOutbox,
    { provide: NOTIFICATION_OUTBOX, useExisting: PrismaOutbox },
    { provide: OUTBOX_QUEUE, useExisting: PrismaOutbox },
    { provide: NOTIFICATION_DIRECTORY, useClass: PrismaNotificationDirectory },
    { provide: DEVICE_TOKEN_REPOSITORY, useClass: PrismaDeviceTokenRepository },
    notificationSenderProvider,
    OutboxDispatcher,
    OutboxDispatchScheduler,
    RegisterDeviceUseCase,
    UnregisterDeviceUseCase,
  ],
  exports: [NOTIFICATION_OUTBOX],
})
export class NotificationsModule {}
