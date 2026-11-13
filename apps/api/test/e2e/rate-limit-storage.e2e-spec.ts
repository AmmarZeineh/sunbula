import request from 'supertest';
import { PrismaThrottlerStorage } from '../../src/shared/infrastructure/prisma-throttler.storage';
import { FixedClock } from '../support/fixed-clock';
import { createTestApp, type TestApp } from '../support/test-app';

const MINUTE = 60_000;
const T0 = new Date('2026-11-13T10:00:00.000Z');
const at = (ms: number) => new Date(T0.getTime() + ms);

/**
 * The rate-limit counters live in Postgres, so every API instance (and every serverless
 * invocation) shares one budget per client.
 */
describe('PrismaThrottlerStorage', () => {
  let t: TestApp;
  let clock: FixedClock;
  let storage: PrismaThrottlerStorage;
  let keySeq = 0;
  const freshKey = () => `test:key-${++keySeq}`;
  const hit = (key: string, limit = 3) => storage.increment(key, MINUTE, limit, MINUTE, 'auth');

  beforeAll(async () => {
    t = await createTestApp();
  });
  afterAll(async () => {
    await t.close();
  });
  beforeEach(() => {
    clock = new FixedClock(T0);
    storage = new PrismaThrottlerStorage(t.prisma, clock);
  });

  it('counts hits within the window and blocks once the limit is passed', async () => {
    const key = freshKey();
    expect(await hit(key)).toEqual({
      totalHits: 1,
      timeToExpire: 60,
      isBlocked: false,
      timeToBlockExpire: 0,
    });
    clock.set(at(10_000));
    expect((await hit(key)).totalHits).toBe(2);
    expect((await hit(key)).isBlocked).toBe(false);

    const blocked = await hit(key);
    expect(blocked).toEqual({
      totalHits: 4,
      timeToExpire: 50,
      isBlocked: true,
      timeToBlockExpire: 60,
    });
  });

  it('keeps a blocked key blocked for the block duration, then starts a new window', async () => {
    const key = freshKey();
    for (let i = 0; i < 3; i++) await hit(key);
    clock.set(at(30_000));
    expect((await hit(key)).isBlocked).toBe(true);

    // The window ended, but the block (one minute from the 4th hit) has not.
    clock.set(at(MINUTE + 1_000));
    expect(await hit(key)).toMatchObject({ isBlocked: true, timeToBlockExpire: 29 });

    clock.set(at(MINUTE + 30_000));
    expect(await hit(key)).toEqual({
      totalHits: 1,
      timeToExpire: 60,
      isBlocked: false,
      timeToBlockExpire: 0,
    });
  });

  it('starts a new window once the old one has ended', async () => {
    const key = freshKey();
    await hit(key);
    await hit(key);
    clock.set(at(MINUTE));
    expect((await hit(key)).totalHits).toBe(1);
  });

  it('keeps separate budgets per key and per throttler', async () => {
    const key = freshKey();
    for (let i = 0; i < 4; i++) await hit(key);
    expect((await hit(freshKey())).isBlocked).toBe(false);
    expect((await storage.increment(key, MINUTE, 3, MINUTE, 'person')).isBlocked).toBe(false);
  });

  it('shares one budget between instances on the same database', async () => {
    const key = freshKey();
    const other = new PrismaThrottlerStorage(t.prisma, clock);
    await hit(key);
    await other.increment(key, MINUTE, 3, MINUTE, 'auth');
    await hit(key);
    expect((await other.increment(key, MINUTE, 3, MINUTE, 'auth')).isBlocked).toBe(true);
  });

  it('counts concurrent hits exactly', async () => {
    const key = freshKey();
    const results = await Promise.all(Array.from({ length: 20 }, () => hit(key, 100)));
    expect(results.map((r) => r.totalHits).sort((a, b) => a - b)).toEqual(
      Array.from({ length: 20 }, (_, i) => i + 1),
    );
  });

  it('deletes buckets whose window and block have both ended', async () => {
    const stale = freshKey();
    const blocked = freshKey();
    await hit(stale);
    for (let i = 0; i < 3; i++) await hit(blocked);
    clock.set(at(30_000));
    await hit(blocked); // blocked until 90 s

    clock.set(at(MINUTE + 1_000));
    await hit(freshKey());

    const keys = (await t.prisma.rateLimitBucket.findMany({ select: { key: true } })).map(
      (b) => b.key,
    );
    expect(keys).not.toContain(`auth:${stale}`);
    expect(keys).toContain(`auth:${blocked}`);
  });

  it('is the store the API counts sign-in attempts in', async () => {
    await t.prisma.rateLimitBucket.deleteMany();
    await request(t.app.getHttpServer())
      .post('/api/v1/auth/login')
      .send({ phone: '+963944170001', password: 'sunbula-pass' })
      .expect(401);
    expect(await t.prisma.rateLimitBucket.count({ where: { key: { startsWith: 'auth:' } } })).toBe(
      1,
    );
  });
});
