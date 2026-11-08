import { Client } from 'pg';
import { NOTIFICATION_SENDER } from '../../src/modules/notifications/application/notification-sender.port';
import { OutboxDispatcher } from '../../src/modules/notifications/application/outbox-dispatcher';
import { CLOCK } from '../../src/shared/domain/clock';
import { newId } from '../../src/shared/domain/ids';
import { FixedClock } from '../support/fixed-clock';
import { FakeNotificationSender } from '../support/notification-fakes';
import { createTestApp, type TestApp } from '../support/test-app';

const NOW = new Date('2026-11-04T10:00:00Z');

/** A student of a circle, with one guardian whose device has token `token`. */
async function seedFamily(
  t: TestApp,
  token: string,
): Promise<{ studentId: string; circleId: string }> {
  const ids = { manager: newId(), guardian: newId(), mosque: newId(), circle: newId() };
  const studentId = newId();
  await t.prisma.account.createMany({
    data: [
      { id: ids.manager, phone: '+963944930001' },
      { id: ids.guardian, phone: '+963944930002' },
    ],
  });
  await t.prisma.mosque.create({
    data: { id: ids.mosque, name: 'Mosque', managerAccountId: ids.manager, createdAt: NOW },
  });
  await t.prisma.circle.create({
    data: {
      id: ids.circle,
      mosqueId: ids.mosque,
      name: 'الفجر',
      teacherAccountId: ids.manager,
      scheduleDays: [3],
      createdAt: NOW,
    },
  });
  await t.prisma.student.create({
    data: {
      id: studentId,
      fullName: 'عمر',
      currentCircleId: ids.circle,
      currentMosqueId: ids.mosque,
      createdAt: NOW,
    },
  });
  await t.prisma.studentGuardian.create({
    data: { id: newId(), studentId, accountId: ids.guardian, addedBy: ids.manager, addedAt: NOW },
  });
  await t.prisma.deviceToken.create({
    data: { id: newId(), accountId: ids.guardian, token, platform: 'ANDROID', lastSeenAt: NOW },
  });
  return { studentId, circleId: ids.circle };
}

describe('notifications on shutdown', () => {
  it('closing the app waits for the send in flight, records it before Prisma disconnects, and releases the rest', async () => {
    const sender = new FakeNotificationSender();
    const t = await createTestApp({
      overrides: [
        { provide: CLOCK, useValue: new FixedClock(NOW) },
        { provide: NOTIFICATION_SENDER, useValue: sender },
      ],
    });
    const databaseUrl = process.env['DATABASE_URL'];
    try {
      const { studentId, circleId } = await seedFamily(t, 'guardian-phone');
      const eventIds = [newId(), newId()];
      await t.prisma.outboxEvent.createMany({
        data: eventIds.map((id, i) => ({
          id,
          type: 'ABSENCE_RECORDED' as const,
          payload: { studentId, sessionId: newId(), circleId, date: '2026-11-04' },
          createdAt: new Date(NOW.getTime() + i),
        })),
      });
      // Shutdown steps in the order they happen.
      const steps: string[] = [];
      const dispatcher = t.app.get(OutboxDispatcher);
      const drain = dispatcher.drain.bind(dispatcher);
      jest.spyOn(dispatcher, 'drain').mockImplementation(async () => {
        await drain();
        steps.push('drained');
      });
      const disconnect = t.prisma.$disconnect.bind(t.prisma);
      jest.spyOn(t.prisma, '$disconnect').mockImplementation(async () => {
        steps.push('prisma disconnected');
        await disconnect();
      });
      let sending: () => void = () => undefined;
      const sendStarted = new Promise<void>((started) => {
        sender.duringSend = () =>
          new Promise<void>((finish) => {
            sending = finish;
            started();
          });
      });

      const tick = dispatcher.tick();
      await sendStarted;
      const closing = t.app.close();
      await new Promise((resolve) => setTimeout(resolve, 100));
      expect(steps).toEqual([]);
      sending();
      await closing;
      await tick;

      expect(steps).toEqual(['drained', 'prisma disconnected']);
      expect(sender.sent).toHaveLength(1);
      const db = new Client({ connectionString: databaseUrl });
      await db.connect();
      try {
        const { rows } = await db.query<{
          id: string;
          sentAt: Date | null;
          claimToken: string | null;
        }>(`SELECT "id", "sentAt", "claimToken" FROM "OutboxEvent" ORDER BY "createdAt"`);
        expect(rows).toEqual([
          { id: eventIds[0], sentAt: NOW, claimToken: null },
          { id: eventIds[1], sentAt: null, claimToken: null },
        ]);
      } finally {
        await db.end();
      }
    } finally {
      await t.close();
    }
  });
});
