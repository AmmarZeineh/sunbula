import { cert, getApps, initializeApp } from 'firebase-admin/app';
import { getMessaging, type MulticastMessage, type BatchResponse } from 'firebase-admin/messaging';
import type {
  DeliveryReport,
  NotificationSender,
  PushMessage,
} from '../application/notification-sender.port';

/** The one Firebase Messaging call the sender makes (a seam for tests). */
export interface MulticastMessaging {
  sendEachForMulticast(message: MulticastMessage): Promise<BatchResponse>;
}

/** FCM accepts at most 500 tokens per multicast. */
const MULTICAST_LIMIT = 500;
const FIREBASE_APP_NAME = 'sunbula-push';
/** FCM errors meaning the token will never work again; its DeviceToken row is deleted. */
const UNREGISTERED_CODES = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
]);

/** Sends pushes through Firebase Cloud Messaging. */
export class FcmSender implements NotificationSender {
  constructor(private readonly messaging: MulticastMessaging) {}

  /** Throws at startup when the key is not JSON; the message never echoes the key. */
  static fromServiceAccountJson(json: string): FcmSender {
    let serviceAccount: object;
    try {
      serviceAccount = JSON.parse(json) as object;
    } catch {
      throw new Error('FIREBASE_SERVICE_ACCOUNT_JSON is not valid JSON');
    }
    const app =
      getApps().find((a) => a.name === FIREBASE_APP_NAME) ??
      initializeApp({ credential: cert(serviceAccount) }, FIREBASE_APP_NAME);
    return new FcmSender(getMessaging(app));
  }

  async send(tokens: readonly string[], message: PushMessage): Promise<DeliveryReport[]> {
    const reports: DeliveryReport[] = [];
    for (let start = 0; start < tokens.length; start += MULTICAST_LIMIT) {
      const chunk = tokens.slice(start, start + MULTICAST_LIMIT);
      const batch = await this.messaging.sendEachForMulticast({
        tokens: chunk,
        notification: { title: message.title, body: message.body },
        data: message.data,
      });
      batch.responses.forEach((response, i) => {
        const token = chunk[i];
        if (token === undefined) return;
        if (response.success) {
          reports.push({ token, outcome: 'delivered' });
          return;
        }
        const code = response.error?.code ?? 'messaging/unknown-error';
        reports.push(
          UNREGISTERED_CODES.has(code)
            ? { token, outcome: 'unregistered' }
            : { token, outcome: 'failed', error: code },
        );
      });
    }
    return reports;
  }
}
