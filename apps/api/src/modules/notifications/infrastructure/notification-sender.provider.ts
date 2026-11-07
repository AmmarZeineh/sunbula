import { type FactoryProvider, Logger } from '@nestjs/common';
import { APP_CONFIG, type AppConfig } from '../../../shared/infrastructure/config';
import {
  NOTIFICATION_SENDER,
  type NotificationSender,
} from '../application/notification-sender.port';
import { FcmSender } from './fcm.sender';
import { LoggingNotificationSender } from './logging.sender';

/**
 * FCM when a service account is configured; otherwise one message at startup (an error in
 * production, where pushes are expected, a warning elsewhere) and a sender that only logs.
 */
export function createNotificationSender(
  options: { serviceAccountJson: string | null; isProduction: boolean },
  logger: Logger,
): NotificationSender {
  if (options.serviceAccountJson !== null) {
    return FcmSender.fromServiceAccountJson(options.serviceAccountJson);
  }
  const message =
    'FIREBASE_SERVICE_ACCOUNT_JSON is not set: push notifications are logged, not sent';
  if (options.isProduction) logger.error(message);
  else logger.warn(message);
  return new LoggingNotificationSender();
}

export const notificationSenderProvider: FactoryProvider<NotificationSender> = {
  provide: NOTIFICATION_SENDER,
  inject: [APP_CONFIG],
  useFactory: (config: AppConfig) =>
    createNotificationSender(
      { serviceAccountJson: config.firebaseServiceAccountJson, isProduction: config.isProduction },
      new Logger('Notifications'),
    ),
};
