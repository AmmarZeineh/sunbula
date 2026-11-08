import request from 'supertest';
import { bearer, seedLoggedIn } from '../support/auth-helpers';
import { createTestApp, type TestApp } from '../support/test-app';

/** Restores the real limits (test-env.ts raises them for the other e2e files). */
function realLimits(trustProxy: string | undefined): void {
  process.env['AUTH_THROTTLE_LIMIT'] = '10';
  process.env['AUTH_PHONE_THROTTLE_LIMIT'] = '5';
  if (trustProxy === undefined) delete process.env['TRUST_PROXY'];
  else process.env['TRUST_PROXY'] = trustProxy;
}

let phoneSeq = 0;
/** A number never used before in this file, so its per-phone budget is untouched. */
const freshPhone = () => `+96394417${String(++phoneSeq).padStart(4, '0')}`;

describe('auth throttling behind one proxy hop (TRUST_PROXY=1)', () => {
  let t: TestApp;
  let ipSeq = 0;
  /** A client address never used before in this test app, as the proxy reports it. */
  const freshIp = () => `203.0.113.${++ipSeq}`;

  beforeAll(async () => {
    realLimits('1');
    t = await createTestApp();
  });
  afterAll(async () => {
    await t.close();
  });

  const post = (path: string, body: object, ip: string) =>
    request(t.app.getHttpServer())
      .post(`/api/v1/${path}`)
      .set('X-Forwarded-For', ip)
      .send(body as Record<string, unknown>);
  const login = (phone: string, ip: string) =>
    post('auth/login', { phone, password: 'sunbula-pass' }, ip);
  const redeem = (phone: string, ip: string) =>
    post('auth/redeem', { phone, code: 'ABCDEFGH', password: 'sunbula-pass' }, ip);

  it('allows 10 login/redeem requests per minute per client IP, then → 429 TOO_MANY_REQUESTS', async () => {
    const ip = freshIp();
    for (let i = 0; i < 5; i++) {
      await login(freshPhone(), ip).expect(401);
      await redeem(freshPhone(), ip).expect(401);
    }
    const r = await login(freshPhone(), ip).expect(429);
    expect(r.body.error.code).toBe('TOO_MANY_REQUESTS');
    await redeem(freshPhone(), ip).expect(429);

    // Another client behind the same proxy keeps its own budget.
    await login(freshPhone(), freshIp()).expect(401);
  });

  it('allows 5 login/redeem attempts per minute per phone, in any format and from any IP', async () => {
    const local = freshPhone().replace('+963', '0');
    const formats = [local, `+963${local.slice(1)}`, `00963${local.slice(1)}`];
    for (let i = 0; i < 5; i++) {
      const phone = formats[i % formats.length] ?? local;
      await (i % 2 === 0 ? login(phone, freshIp()) : redeem(phone, freshIp())).expect(401);
    }
    const r = await login(`+963 ${local.slice(1)}`, freshIp()).expect(429);
    expect(r.body.error.code).toBe('TOO_MANY_REQUESTS');
    await redeem(local, freshIp()).expect(429);

    // Other numbers are not affected.
    await login(freshPhone(), freshIp()).expect(401);
  });

  it('does not throttle /auth/refresh or /auth/logout', async () => {
    const ip = freshIp();
    for (let i = 0; i < 30; i++) {
      await post('auth/refresh', { refreshToken: `unknown-${i}` }, ip).expect(401);
      await post('auth/logout', { refreshToken: `unknown-${i}` }, ip).expect(204);
    }
    // Refreshes and logouts used none of the client's login budget.
    await login(freshPhone(), ip).expect(401);
  });

  it('allows 5 password changes per minute per account, then → 429 TOO_MANY_REQUESTS', async () => {
    const owner = await seedLoggedIn(t, freshPhone());
    const other = await seedLoggedIn(t, freshPhone());
    const change = (accessToken: string) =>
      request(t.app.getHttpServer())
        .post('/api/v1/me/password')
        .set(bearer(accessToken))
        .set('X-Forwarded-For', freshIp())
        .send({ currentPassword: 'wrong-password', newPassword: 'another-pass' });
    for (let i = 0; i < 5; i++) await change(owner.accessToken).expect(401);
    const r = await change(owner.accessToken).expect(429);
    expect(r.body.error.code).toBe('TOO_MANY_REQUESTS');

    await change(other.accessToken).expect(401);
  });

  it('does not throttle other routes', async () => {
    await request(t.app.getHttpServer()).get('/api/v1/health').expect(200);
  });
});

describe('auth throttling without TRUST_PROXY (the default)', () => {
  let t: TestApp;
  beforeAll(async () => {
    realLimits(undefined);
    t = await createTestApp();
  });
  afterAll(async () => {
    await t.close();
  });

  it('ignores X-Forwarded-For: a client cannot buy a fresh budget by sending one', async () => {
    const login = (ip: string) =>
      request(t.app.getHttpServer())
        .post('/api/v1/auth/login')
        .set('X-Forwarded-For', ip)
        .send({ phone: freshPhone(), password: 'sunbula-pass' });
    for (let i = 0; i < 10; i++) await login(`198.51.100.${i + 1}`).expect(401);
    await login('198.51.100.200').expect(429);
  });
});
