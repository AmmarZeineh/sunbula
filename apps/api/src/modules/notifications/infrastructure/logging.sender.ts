import { Logger } from '@nestjs/common';
import type {
  DeliveryReport,
  NotificationSender,
  PushMessage,
} from '../application/notification-sender.port';

/**
 * Stands in for FCM when no Firebase credentials are configured (local development): logs that
 * a push would have gone out, never its tokens or text, and reports every device as delivered.
 */
export class LoggingNotificationSender implements NotificationSender {
  private readonly logger = new Logger('Notifications');

  async send(tokens: readonly string[], message: PushMessage): Promise<DeliveryReport[]> {
    this.logger.log(
      `Push not sent (no FCM credentials): ${message.data['type'] ?? 'unknown'} to ${tokens.length} device(s)`,
    );
    return tokens.map((token) => ({ token, outcome: 'delivered' }));
  }
}
