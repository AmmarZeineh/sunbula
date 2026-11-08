/** A push notification: the visible text and the data the app deep-links with. */
export interface PushMessage {
  title: string;
  body: string;
  /** String values only (FCM data payload). */
  data: Record<string, string>;
}

/**
 * The outcome for one device. `unregistered`: the token is dead (app uninstalled, token
 * rotated) and should be forgotten. `failed`: a send error worth retrying.
 */
export type DeliveryReport =
  | { token: string; outcome: 'delivered' }
  | { token: string; outcome: 'unregistered' }
  | { token: string; outcome: 'failed'; error: string };

export interface NotificationSender {
  /** Sends the message to every token; one report per token, in order. */
  send(tokens: readonly string[], message: PushMessage): Promise<DeliveryReport[]>;
}

export const NOTIFICATION_SENDER = Symbol('NOTIFICATION_SENDER');
