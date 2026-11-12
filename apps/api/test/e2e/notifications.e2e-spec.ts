import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { Client } from 'pg';
import request from 'supertest';
import {
  ACCESS_TOKEN_SERVICE,
  type AccessTokenService,
} from '../../src/modules/identity/application/token.port';
import { NOTIFICATION_SENDER } from '../../src/modules/notifications/application/notification-sender.port';
import { OutboxDispatcher } from '../../src/modules/notifications/application/outbox-dispatcher';
import {
  OUTBOX_QUEUE,
  type OutboxQueue,
} from '../../src/modules/notifications/application/outbox-queue.port';
import {
  NOTIFICATION_OUTBOX,
  type NotificationOutbox,
} from '../../src/shared/application/notification-outbox.port';
import { CLOCK } from '../../src/shared/domain/clock';
import { newId } from '../../src/shared/domain/ids';
import { bearer, seedAccount } from '../support/auth-helpers';
import { FixedClock } from '../support/fixed-clock';
import { FakeNotificationSender } from '../support/notification-fakes';
import { createTestApp, type TestApp } from '../support/test-app';

// Students join well before the Wednesday 2026-11-04 session (13:00 in Damascus).
const JOINING = new Date('2026-10-20T09:00:00Z');
const WEDNESDAY = new Date('2026-11-04T10:00:00Z');
const NABA = { from: { surah: 78, ayah: 1 }, to: { surah: 78, ayah: 40 } };

/** Enqueues an event, then fails: the transaction must leave no outbox row behind. */
@Injectable()
class FailingWrite {
  constructor(@Inject(NOTIFICATION_OUTBOX) private readonly outbox: NotificationOutbox) {}

  @Transactional()
  async run(studentId: string): Promise<void> {
    await this.outbox.enqueue({
      type: 'ABSENCE_RECORDED',
      payload: { studentId, sessionId: newId(), circleId: newId(), date: '2026-11-04' },
    });
    throw new Error('business write failed');
  }
}

/** Fails with the response body, which says why, when the status is not the expected one. */
function expectStatus(r: request.Response, status: number): request.Response {
  if (r.status !== status) {
    throw new Error(`expected ${status}, got ${r.status}: ${JSON.stringify(r.body)}`);
  }
  return r;
}

/** Inserts `count` unsent absence events, oldest first; returns their ids in that order. */
async function insertEventsInto(t: TestApp, count: number): Promise<string[]> {
  const ids = Array.from({ length: count }, () => newId());
  await t.prisma.outboxEvent.createMany({
    data: ids.map((id, i) => ({
      id,
      type: 'ABSENCE_RECORDED' as const,
      payload: { studentId: newId(), sessionId: newId(), circleId: newId(), date: '2026-11-04' },
      createdAt: new Date(WEDNESDAY.getTime() + i),
    })),
  });
  return ids;
}

function nth(ids: readonly string[], i: number): string {
  const id = ids[i];
  if (id === undefined) throw new Error(`no id at ${i}`);
  return id;
}

/** A dispatcher's claim (at WEDNESDAY by default) with the production batch size and lease. */
const claimAll = (queue: OutboxQueue, claimToken = newId(), now = WEDNESDAY) =>
  queue.claim({
    claimToken,
    limit: 100,
    maxAttempts: 10,
    now,
    leaseUntil: new Date(now.getTime() + 300_000),
  });

async function withTimeout<T>(promise: Promise<T>, ms: number): Promise<T> {
  let timer: NodeJS.Timeout | undefined;
  const timeout = new Promise<never>((_, reject) => {
    timer = setTimeout(() => reject(new Error(`still waiting after ${ms} ms`)), ms);
  });
  try {
    return await Promise.race([promise, timeout]);
  } finally {
    clearTimeout(timer);
  }
}

describe('notifications', () => {
  let t: TestApp;
  const clock = new FixedClock(JOINING);
  let sender: FakeNotificationSender;
  let admin: string;
  let managerA: string;
  let teacherA: string;
  let mosqueA: string;
  let phoneSeq = 0;

  const newPhone = () => `+96394492${String(++phoneSeq).padStart(4, '0')}`;
  const http = () => request(t.app.getHttpServer());
  const dispatcher = () => t.app.get(OutboxDispatcher);
  const insertEvents = (count: number) => insertEventsInto(t, count);
  const as = (accountId: string) => {
    const auth = async () =>
      bearer(await t.app.get<AccessTokenService>(ACCESS_TOKEN_SERVICE).sign(accountId));
    return {
      post: async (path: string, body?: object): Promise<request.Response> => {
        const pending = http()
          .post(`/api/v1${path}`)
          .set(await auth());
        return body === undefined ? pending : pending.send(body);
      },
      put: async (path: string, body: object): Promise<request.Response> =>
        http()
          .put(`/api/v1${path}`)
          .set(await auth())
          .send(body),
      patch: async (path: string, body: object): Promise<request.Response> =>
        http()
          .patch(`/api/v1${path}`)
          .set(await auth())
          .send(body),
      delete: async (path: string): Promise<request.Response> =>
        http()
          .delete(`/api/v1${path}`)
          .set(await auth()),
    };
  };

  const registerDevice = async (accountId: string, token: string, platform = 'ANDROID') =>
    expectStatus(await as(accountId).post('/me/devices', { token, platform }), 204);

  /** A Wednesday circle «الفجر» of teacher A with one student «عمر» and two guardians. */
  async function family() {
    clock.set(JOINING);
    const circle = expectStatus(
      await as(managerA).post(`/mosques/${mosqueA}/circles`, {
        name: 'الفجر',
        teacherPhone: '+963944920003',
        teacherName: 'Teacher',
        scheduleDays: [3],
      }),
      201,
    ).body as { circle: { id: string } };
    const [motherPhone, fatherPhone] = [newPhone(), newPhone()];
    const student = expectStatus(
      await as(teacherA).post(`/circles/${circle.circle.id}/students`, {
        fullName: 'عمر',
        gender: 'MALE',
        guardians: [
          { phone: motherPhone, name: 'Mother' },
          { phone: fatherPhone, name: 'Father' },
        ],
      }),
      201,
    ).body as { student: { id: string } };
    const accountOf = async (phone: string) =>
      (await t.prisma.account.findUniqueOrThrow({ where: { phone } })).id;
    clock.set(WEDNESDAY);
    return {
      circleId: circle.circle.id,
      studentId: student.student.id,
      mother: await accountOf(motherPhone),
      father: await accountOf(fatherPhone),
    };
  }

  const submitRecitation = (studentId: string, body: object) =>
    as(teacherA).post(`/students/${studentId}/recitations`, body);

  async function markAbsent(circleId: string, studentId: string) {
    const session = expectStatus(await as(teacherA).post(`/circles/${circleId}/sessions`), 201)
      .body as { id: string };
    expectStatus(
      await as(teacherA).put(`/sessions/${session.id}/attendance`, {
        records: [{ studentId, status: 'ABSENT' }],
      }),
      200,
    );
    return session.id;
  }

  const outboxRows = (studentId: string) =>
    t.prisma.outboxEvent.findMany({
      where: { payload: { path: ['studentId'], equals: studentId } },
      orderBy: { createdAt: 'asc' },
    });

  beforeAll(async () => {
    sender = new FakeNotificationSender();
    t = await createTestApp({
      providers: [FailingWrite],
      overrides: [
        { provide: CLOCK, useValue: clock },
        { provide: NOTIFICATION_SENDER, useValue: sender },
      ],
    });
    admin = (await seedAccount(t, '+963944920000', { isPlatformAdmin: true })).accountId;
    managerA = (await seedAccount(t, '+963944920001')).accountId;
    teacherA = (await seedAccount(t, '+963944920003')).accountId;
    mosqueA = (
      expectStatus(
        await as(admin).post('/admin/mosques', {
          name: 'Mosque A',
          managerPhone: '+963944920001',
          managerName: 'Manager',
        }),
        201,
      ).body as { mosque: { id: string } }
    ).mosque.id;
  });
  afterAll(async () => {
    await t.close();
  });
  beforeEach(async () => {
    await t.prisma.outboxEvent.deleteMany();
    sender.sent.length = 0;
    sender.unregistered.clear();
    sender.failing.clear();
    sender.failWith = null;
  });

  describe('devices', () => {
    it('POST /me/devices registers the token (204); again refreshes it; another account takes it over', async () => {
      const { mother, father } = await family();
      await registerDevice(mother, 'tok-moving', 'IOS');
      expect(
        await t.prisma.deviceToken.findUniqueOrThrow({ where: { token: 'tok-moving' } }),
      ).toMatchObject({ accountId: mother, platform: 'IOS', lastSeenAt: WEDNESDAY });

      const later = new Date(WEDNESDAY.getTime() + 60_000);
      clock.set(later);
      await registerDevice(father, 'tok-moving', 'ANDROID');
      expect(await t.prisma.deviceToken.findMany({ where: { token: 'tok-moving' } })).toEqual([
        expect.objectContaining({ accountId: father, platform: 'ANDROID', lastSeenAt: later }),
      ]);
    });

    it('DELETE /me/devices/:token deletes only the caller’s token; 204 either way', async () => {
      const { mother, father } = await family();
      await registerDevice(mother, 'tok-mother');

      expectStatus(await as(father).delete('/me/devices/tok-mother'), 204);
      expect(await t.prisma.deviceToken.count({ where: { token: 'tok-mother' } })).toBe(1);

      expectStatus(await as(mother).delete('/me/devices/tok-mother'), 204);
      expect(await t.prisma.deviceToken.count({ where: { token: 'tok-mother' } })).toBe(0);
      expectStatus(await as(mother).delete('/me/devices/tok-mother'), 204);
    });

    it('rejects an unknown platform or an empty token (400) and anonymous callers (401)', async () => {
      const { mother } = await family();
      const invalid = [
        { token: 'tok', platform: 'WINDOWS' },
        { token: '  ', platform: 'ANDROID' },
        { platform: 'ANDROID' },
      ];
      for (const body of invalid) {
        const r = await as(mother).post('/me/devices', body);
        expect({ status: r.status, code: r.body?.error?.code }).toEqual({
          status: 400,
          code: 'VALIDATION_FAILED',
        });
      }
      await http().post('/api/v1/me/devices').send({ token: 'tok', platform: 'IOS' }).expect(401);
      await http().delete('/api/v1/me/devices/tok').expect(401);
    });
  });

  describe('outbox rows', () => {
    it('one OutboxEvent row per recitation submit; none for a replay or a correction', async () => {
      const { circleId, studentId } = await family();
      const body = { idempotencyKey: newId(), ...NABA, grade: 'VERY_GOOD', mistakes: [] };
      const recitation = expectStatus(await submitRecitation(studentId, body), 201).body as {
        id: string;
      };
      expectStatus(await submitRecitation(studentId, body), 200);
      expectStatus(
        await as(teacherA).put(`/recitations/${recitation.id}`, {
          ...NABA,
          grade: 'GOOD',
          mistakes: [],
        }),
        200,
      );

      const rows = await outboxRows(studentId);
      expect(rows).toEqual([
        expect.objectContaining({
          type: 'RECITATION_RECORDED',
          payload: {
            recitationId: recitation.id,
            studentId,
            circleId,
            from: NABA.from,
            to: NABA.to,
            grade: 'VERY_GOOD',
            date: '2026-11-04',
          },
          createdAt: WEDNESDAY,
          sentAt: null,
          attempts: 0,
          lastError: null,
        }),
      ]);
    });

    it('one OutboxEvent row for the first ABSENT; none when ABSENT is saved again', async () => {
      const { circleId, studentId } = await family();
      const sessionId = await markAbsent(circleId, studentId);
      expectStatus(
        await as(teacherA).put(`/sessions/${sessionId}/attendance`, {
          records: [{ studentId, status: 'ABSENT' }],
        }),
        200,
      );

      const rows = await outboxRows(studentId);
      expect(rows.map((r) => ({ type: r.type, payload: r.payload }))).toEqual([
        {
          type: 'ABSENCE_RECORDED',
          payload: { studentId, sessionId, circleId, date: '2026-11-04' },
        },
      ]);
    });

    it('a rolled-back transaction leaves no outbox row', async () => {
      const studentId = newId();
      await expect(t.app.get(FailingWrite).run(studentId)).rejects.toThrow('business write failed');
      expect(await outboxRows(studentId)).toEqual([]);
    });
  });

  describe('dispatch', () => {
    it('delivers the Arabic texts to the devices of active guardians only, and marks the events sent', async () => {
      const { circleId, studentId, mother, father } = await family();
      await registerDevice(mother, 'mother-phone');
      await registerDevice(father, 'father-phone');
      expectStatus(await as(teacherA).delete(`/students/${studentId}/guardians/${father}`), 204);
      const recitation = expectStatus(
        await submitRecitation(studentId, {
          idempotencyKey: newId(),
          ...NABA,
          grade: 'EXCELLENT',
          mistakes: [],
        }),
        201,
      ).body as { id: string };
      const sessionId = await markAbsent(circleId, studentId);

      await dispatcher().tick();

      expect(sender.sent).toEqual([
        {
          tokens: ['mother-phone'],
          message: {
            title: 'عمر',
            body: 'سمّع عمر اليوم النبإ ١ إلى ٤٠، التقدير: ممتاز',
            data: { type: 'RECITATION_RECORDED', studentId, recitationId: recitation.id },
          },
        },
        {
          tokens: ['mother-phone'],
          message: {
            title: 'عمر',
            body: 'غاب عمر اليوم عن الفجر',
            data: { type: 'ABSENCE_RECORDED', studentId, sessionId },
          },
        },
      ]);
      const rows = await outboxRows(studentId);
      const outcome = (r: (typeof rows)[number]) => ({
        sentAt: r.sentAt,
        claimToken: r.claimToken,
        claimedUntil: r.claimedUntil,
      });
      expect(rows.map(outcome)).toEqual([
        { sentAt: WEDNESDAY, claimToken: null, claimedUntil: null },
        { sentAt: WEDNESDAY, claimToken: null, claimedUntil: null },
      ]);

      sender.sent.length = 0;
      await dispatcher().tick();
      expect(sender.sent).toEqual([]);
    });

    it("names the session's date when it is not today, with the gender read at send time", async () => {
      const { studentId, mother } = await family();
      await registerDevice(mother, 'mother-phone');
      clock.set(new Date('2026-11-05T08:00:00Z'));
      expectStatus(
        await submitRecitation(studentId, {
          idempotencyKey: newId(),
          ...NABA,
          grade: 'GOOD',
          mistakes: [],
          sessionDate: '2026-11-04',
          recordedAt: WEDNESDAY.toISOString(),
        }),
        201,
      );
      const [row] = await outboxRows(studentId);
      expect(row?.payload).toMatchObject({ date: '2026-11-04' });
      expectStatus(await as(teacherA).patch(`/students/${studentId}`, { gender: 'FEMALE' }), 200);

      await dispatcher().tick();

      expect(sender.sent.map(({ message: { title, body } }) => ({ title, body }))).toEqual([
        { title: 'عمر', body: 'سمّعت عمر يوم ٤ نوفمبر النبإ ١ إلى ٤٠، التقدير: جيد' },
      ]);
    });

    it('a recitation event stored without a date is named by the day it was enqueued', async () => {
      const { studentId, circleId, mother } = await family();
      await registerDevice(mother, 'mother-phone');
      await t.prisma.outboxEvent.create({
        data: {
          id: newId(),
          type: 'RECITATION_RECORDED',
          payload: { recitationId: newId(), studentId, circleId, ...NABA, grade: 'EXCELLENT' },
          createdAt: WEDNESDAY,
        },
      });
      clock.set(new Date('2026-11-05T08:00:00Z'));

      await dispatcher().tick();

      expect(sender.sent.map((m) => m.message.body)).toEqual([
        'سمّع عمر يوم ٤ نوفمبر النبإ ١ إلى ٤٠، التقدير: ممتاز',
      ]);
    });

    it('a failed send increments attempts and is retried after 10 s; unregistered tokens are deleted', async () => {
      const { circleId, studentId, mother, father } = await family();
      await registerDevice(mother, 'mother-phone');
      await registerDevice(father, 'father-old-phone');
      await markAbsent(circleId, studentId);
      sender.failWith = new Error('connect ETIMEDOUT');

      await dispatcher().tick();
      expect(await outboxRows(studentId)).toEqual([
        expect.objectContaining({
          sentAt: null,
          attempts: 1,
          lastError: 'connect ETIMEDOUT',
          claimToken: null,
          claimedUntil: null,
          nextAttemptAt: new Date(WEDNESDAY.getTime() + 10_000),
        }),
      ]);

      sender.failWith = null;
      sender.unregistered.add('father-old-phone');
      clock.set(new Date(WEDNESDAY.getTime() + 9_999));
      await dispatcher().tick();
      expect(sender.sent).toEqual([]);

      const retry = new Date(WEDNESDAY.getTime() + 10_000);
      clock.set(retry);
      await dispatcher().tick();
      expect(await outboxRows(studentId)).toEqual([
        expect.objectContaining({ sentAt: retry, attempts: 1 }),
      ]);
      expect(await t.prisma.deviceToken.count({ where: { token: 'father-old-phone' } })).toBe(0);
      expect(await t.prisma.deviceToken.count({ where: { token: 'mother-phone' } })).toBe(1);
    });

    it('an event without guardian devices is marked sent; one with 10 failed sends is never claimed', async () => {
      const { circleId, studentId } = await family();
      await markAbsent(circleId, studentId);
      const exhausted = await t.prisma.outboxEvent.create({
        data: {
          id: newId(),
          type: 'ABSENCE_RECORDED',
          payload: { studentId, sessionId: newId(), circleId, date: '2026-11-04' },
          createdAt: WEDNESDAY,
          attempts: 10,
          lastError: 'unavailable',
        },
      });

      await dispatcher().tick();

      expect(sender.sent).toEqual([]);
      const rows = await outboxRows(studentId);
      expect(rows.find((r) => r.id !== exhausted.id)?.sentAt).toEqual(WEDNESDAY);
      expect(rows.find((r) => r.id === exhausted.id)).toMatchObject({ sentAt: null, attempts: 10 });
    });

    it('a claim skips events another instance is claiming, without waiting for it', async () => {
      const ids = await insertEvents(30);
      const queue = t.app.get<OutboxQueue>(OUTBOX_QUEUE);
      const rival = new Client({ connectionString: process.env['DATABASE_URL'] });
      await rival.connect();
      try {
        // Another instance is between selecting its batch and stamping its lease.
        await rival.query('BEGIN');
        await rival.query(
          `SELECT "id" FROM "OutboxEvent" ORDER BY "createdAt", "id" LIMIT 10 FOR UPDATE`,
        );
        const claimed = await withTimeout(claimAll(queue), 5_000);
        expect(claimed.map((c) => c.id)).toEqual(ids.slice(10));
      } finally {
        await rival.query('ROLLBACK');
        await rival.end();
      }
      expect((await claimAll(queue)).map((c) => c.id)).toEqual(ids.slice(0, 10));
      expect(await claimAll(queue)).toEqual([]);
    });

    it('concurrent claims (two API instances) get disjoint events, at most 100 each', async () => {
      const ids = await insertEvents(150);
      const queue = t.app.get<OutboxQueue>(OUTBOX_QUEUE);

      const [a, b] = await Promise.all([claimAll(queue), claimAll(queue)]);
      const claimed = [...a, ...b].map((c) => c.id);

      expect(new Set(claimed).size).toBe(claimed.length);
      expect(claimed.sort()).toEqual([...ids].sort());
      expect(Math.max(a.length, b.length)).toBeLessThanOrEqual(100);
      expect(await claimAll(queue)).toEqual([]);
      expect(a[0]?.event).toEqual({
        type: 'ABSENCE_RECORDED',
        payload: expect.objectContaining({ date: '2026-11-04' }),
      });
    });

    it('outcome writes are fenced by the claim token: a stale claimer changes nothing', async () => {
      const id = nth(await insertEvents(1), 0);
      const queue = t.app.get<OutboxQueue>(OUTBOX_QUEUE);
      const stale = newId();
      const current = newId();
      await claimAll(queue, stale);
      // The stale claim's lease ran out and another dispatcher claimed the event.
      const afterLease = new Date(WEDNESDAY.getTime() + 300_000);
      expect((await claimAll(queue, current, afterLease)).map((c) => c.id)).toEqual([id]);

      expect(await queue.markSent(id, stale, afterLease)).toBe(false);
      expect(await queue.markFailed(id, stale, 'late', afterLease)).toBe(false);
      expect(await queue.giveUp(id, stale, 'late', 10)).toBe(false);
      await queue.release([id], stale);
      expect(await t.prisma.outboxEvent.findUniqueOrThrow({ where: { id: id } })).toMatchObject({
        sentAt: null,
        attempts: 0,
        lastError: null,
        claimToken: current,
        claimedUntil: new Date(afterLease.getTime() + 300_000),
      });

      expect(await queue.markSent(id, current, afterLease)).toBe(true);
      expect(await t.prisma.outboxEvent.findUniqueOrThrow({ where: { id: id } })).toMatchObject({
        sentAt: afterLease,
        claimToken: null,
        claimedUntil: null,
      });
    });

    it('a failed event is not claimed before its nextAttemptAt; a given-up one never again', async () => {
      const ids = await insertEvents(2);
      const [failing, givingUp] = [nth(ids, 0), nth(ids, 1)];
      const queue = t.app.get<OutboxQueue>(OUTBOX_QUEUE);
      const token = newId();
      await claimAll(queue, token);
      const retryAt = new Date(WEDNESDAY.getTime() + 20_000);
      expect(await queue.markFailed(failing, token, 'unavailable', retryAt)).toBe(true);
      expect(await queue.giveUp(givingUp, token, 'STUDENT_NOT_FOUND', 10)).toBe(true);

      expect(await claimAll(queue, newId(), new Date(retryAt.getTime() - 1))).toEqual([]);
      expect((await claimAll(queue, newId(), retryAt)).map((c) => c.id)).toEqual([failing]);
      expect(
        await t.prisma.outboxEvent.findUniqueOrThrow({ where: { id: givingUp } }),
      ).toMatchObject({ attempts: 10, lastError: 'STUDENT_NOT_FOUND', claimToken: null });
      const nextDay = new Date(WEDNESDAY.getTime() + 86_400_000);
      expect((await claimAll(queue, newId(), nextDay)).map((c) => c.id)).toEqual([failing]);
    });
  });
});
