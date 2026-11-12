import request from 'supertest';
import { OutboxDispatcher } from '../../src/modules/notifications/application/outbox-dispatcher';
import { createTestApp, type TestApp } from '../support/test-app';

const SECRET = 'outbox-dispatch-secret-of-at-least-32-chars';
const PATH = '/api/v1/internal/outbox/dispatch';

/** Counts the batches the endpoint asks for; delivery itself is covered by notifications.e2e. */
class CountingDispatcher {
  ticks = 0;
  tick(): Promise<void> {
    this.ticks++;
    return Promise.resolve();
  }
  drain(): Promise<void> {
    return Promise.resolve();
  }
}

/**
 * A scheduler outside the API (serverless hosting has no long-running process) calls this every
 * minute to deliver the notification outbox.
 */
describe('POST /internal/outbox/dispatch', () => {
  describe('with OUTBOX_DISPATCH_SECRET set', () => {
    let t: TestApp;
    const dispatcher = new CountingDispatcher();

    beforeAll(async () => {
      process.env['OUTBOX_DISPATCH_SECRET'] = SECRET;
      t = await createTestApp({ overrides: [{ provide: OutboxDispatcher, useValue: dispatcher }] });
    });
    afterAll(async () => {
      delete process.env['OUTBOX_DISPATCH_SECRET'];
      await t.close();
    });
    beforeEach(() => {
      dispatcher.ticks = 0;
    });

    const post = () => request(t.app.getHttpServer()).post(PATH);

    it('dispatches one batch for the secret → 204', async () => {
      await post().set('Authorization', `Bearer ${SECRET}`).expect(204);
      expect(dispatcher.ticks).toBe(1);
    });

    it('refuses a missing, wrong or non-Bearer secret → 401 UNAUTHENTICATED, nothing dispatched', async () => {
      for (const header of [undefined, `Bearer ${SECRET}x`, `Bearer ${SECRET.slice(1)}`, SECRET]) {
        const req = post();
        if (header !== undefined) req.set('Authorization', header);
        const r = await req.expect(401);
        expect(r.body.error.code).toBe('UNAUTHENTICATED');
      }
      expect(dispatcher.ticks).toBe(0);
    });

    it('refuses a user access token: only the scheduler may dispatch', async () => {
      await post().set('Authorization', 'Bearer eyJhbGciOiJIUzI1NiJ9.e30.x').expect(401);
      expect(dispatcher.ticks).toBe(0);
    });
  });

  describe('without OUTBOX_DISPATCH_SECRET', () => {
    let t: TestApp;
    const dispatcher = new CountingDispatcher();

    beforeAll(async () => {
      delete process.env['OUTBOX_DISPATCH_SECRET'];
      t = await createTestApp({ overrides: [{ provide: OutboxDispatcher, useValue: dispatcher }] });
    });
    afterAll(async () => {
      await t.close();
    });

    it('does not exist → 404, whatever the header', async () => {
      await request(t.app.getHttpServer())
        .post(PATH)
        .set('Authorization', `Bearer ${SECRET}`)
        .expect(404);
      expect(dispatcher.ticks).toBe(0);
    });
  });
});
