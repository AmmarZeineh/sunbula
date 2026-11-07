import { type FactoryProvider, Logger } from '@nestjs/common';
import { APP_CONFIG, type AppConfig } from '../../../shared/infrastructure/config';
import {
  NOTIFICATION_SENDER,
  type NotificationSender,
} from '../application/notification-sender.port';
import { FcmSender } from './fcm.sender';
import { LoggingNotificationSender } from './logging.sender';

/** FCM when a service account is configured; otherwise a warning (once, at startup) and logging. */
export function createNotificationSender(
  serviceAccountJson: string | null,
  logger: Logger,
): NotificationSender {
  if (serviceAccountJson !== null) return FcmSender.fromServiceAccountJson(serviceAccountJson);
  logger.warn('FIREBASE_SERVICE_ACCOUNT_JSON is not set: push notifications are logged, not sent');
  return new LoggingNotificationSender();
}

export const notificationSenderProvider: FactoryProvider<NotificationSender> = {
  provide: NOTIFICATION_SENDER,
  inject: [APP_CONFIG],
  useFactory: (config: AppConfig) =>
    createNotificationSender(config.firebaseServiceAccountJson, new Logger('Notifications')),
};
