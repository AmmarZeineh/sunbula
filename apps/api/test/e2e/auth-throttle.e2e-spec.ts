import request from 'supertest';
import { createTestApp, type TestApp } from '../support/test-app';

describe('auth throttling', () => {
  let t: TestApp;
  beforeAll(async () => {
    process.env['AUTH_THROTTLE_LIMIT'] = '10';
    t = await createTestApp();
  });
  afterAll(async () => {
    await t.close();
  });

  it('allows 10 requests per minute per IP across /auth/*, then → 429 TOO_MANY_REQUESTS', async () => {
    const post = (path: string, body: object) =>
      request(t.app.getHttpServer())
        .post(`/api/v1/auth/${path}`)
        .send(body as Record<string, unknown>);
    for (let i = 0; i < 5; i++) {
      await post('login', { phone: '+963944177777', password: 'sunbula-pass' }).expect(401);
      await post('refresh', { refreshToken: 'unknown-token' }).expect(401);
    }
    const r = await post('redeem', {
      phone: '+963944177777',
      code: 'ABCDEFGH',
      password: 'sunbula-pass',
    }).expect(429);
    expect(r.body.error.code).toBe('TOO_MANY_REQUESTS');
  });

  it('does not throttle non-auth routes', async () => {
    await request(t.app.getHttpServer()).get('/api/v1/health').expect(200);
  });
});
