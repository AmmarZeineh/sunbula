import type { BatchResponse, MulticastMessage } from 'firebase-admin/messaging';
import { FcmSender, type MulticastMessaging } from './fcm.sender';

const MESSAGE = { title: 'title', body: 'body', data: { type: 'ABSENCE_RECORDED' } };

const fcmError = (code: string) => ({ code, message: `failure ${code}` });

/** Answers each token by the outcome the test assigned to it (success by default). */
class FakeMessaging implements MulticastMessaging {
  readonly calls: MulticastMessage[] = [];
  readonly errors = new Map<string, string>();

  async sendEachForMulticast(message: MulticastMessage): Promise<BatchResponse> {
    this.calls.push(message);
    const responses = message.tokens.map((token) => {
      const code = this.errors.get(token);
      return code === undefined
        ? { success: true, messageId: `id-${token}` }
        : { success: false, error: fcmError(code) };
    });
    return {
      responses,
      successCount: responses.filter((r) => r.success).length,
      failureCount: responses.filter((r) => !r.success).length,
    } as BatchResponse;
  }
}

describe('FcmSender', () => {
  it('sends one multicast with the notification and data, one report per token', async () => {
    const messaging = new FakeMessaging();
    messaging.errors.set('dead', 'messaging/registration-token-not-registered');
    messaging.errors.set('bad', 'messaging/invalid-registration-token');
    messaging.errors.set('busy', 'messaging/server-unavailable');

    const reports = await new FcmSender(messaging).send(['ok', 'dead', 'bad', 'busy'], MESSAGE);

    expect(messaging.calls).toEqual([
      {
        tokens: ['ok', 'dead', 'bad', 'busy'],
        notification: { title: 'title', body: 'body' },
        data: { type: 'ABSENCE_RECORDED' },
      },
    ]);
    expect(reports).toEqual([
      { token: 'ok', outcome: 'delivered' },
      { token: 'dead', outcome: 'unregistered' },
      { token: 'bad', outcome: 'unregistered' },
      { token: 'busy', outcome: 'failed', error: 'messaging/server-unavailable' },
    ]);
  });

  it('splits more than 500 tokens into several multicasts (the FCM limit)', async () => {
    const messaging = new FakeMessaging();
    const tokens = Array.from({ length: 501 }, (_, i) => `t${i}`);

    const reports = await new FcmSender(messaging).send(tokens, MESSAGE);

    expect(messaging.calls.map((c) => c.tokens.length)).toEqual([500, 1]);
    expect(reports.map((r) => r.token)).toEqual(tokens);
  });

  it('rejects a service account that is not JSON without echoing it', () => {
    expect(() => FcmSender.fromServiceAccountJson('{"private_key": "secret"')).toThrow(
      'FIREBASE_SERVICE_ACCOUNT_JSON is not valid JSON',
    );
    expect(() => FcmSender.fromServiceAccountJson('{"private_key": "secret"')).not.toThrow(
      /secret/,
    );
  });

  it('a token without a response (a short batch) counts as failed, not delivered', async () => {
    const messaging: MulticastMessaging = {
      sendEachForMulticast: async () =>
        ({
          responses: [{ success: true, messageId: 'id-a' }],
          successCount: 1,
          failureCount: 0,
        }) as BatchResponse,
    };

    const reports = await new FcmSender(messaging).send(['a', 'b'], MESSAGE);

    expect(reports).toEqual([
      { token: 'a', outcome: 'delivered' },
      { token: 'b', outcome: 'failed', error: 'messaging/missing-response' },
    ]);
  });
});
