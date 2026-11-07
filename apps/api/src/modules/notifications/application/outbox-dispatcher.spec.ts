import { Logger } from '@nestjs/common';
import type { OutboxEvent } from '../../../shared/application/notification-outbox.port';
import { FixedClock } from '../../../../test/support/fixed-clock';
import { sharedMushafIndex } from '../../../../test/support/mushaf';
import {
  FakeNotificationDirectory,
  FakeNotificationSender,
  InMemoryDeviceTokens,
  InMemoryOutboxQueue,
} from '../../../../test/support/notification-fakes';
import { OutboxDispatcher } from './outbox-dispatcher';

const NOW = new Date('2026-11-04T10:00:00Z');
const STUDENT = '019a4f00-0000-7000-8000-0000000000a1';
const OTHER_STUDENT = '019a4f00-0000-7000-8000-0000000000a2';
const CIRCLE = '019a4f00-0000-7000-8000-0000000000c1';
const SESSION = '019a4f00-0000-7000-8000-0000000000e1';
const RECITATION = '019a4f00-0000-7000-8000-0000000000f1';

const recitationEvent = (studentId = STUDENT): OutboxEvent => ({
  type: 'RECITATION_RECORDED',
  payload: {
    recitationId: RECITATION,
    studentId,
    circleId: CIRCLE,
    from: { surah: 78, ayah: 1 },
    to: { surah: 78, ayah: 40 },
    grade: 'VERY_GOOD',
  },
});

const absenceEvent = (): OutboxEvent => ({
  type: 'ABSENCE_RECORDED',
  payload: { studentId: STUDENT, sessionId: SESSION, circleId: CIRCLE, date: '2026-11-04' },
});

function setup() {
  const clock = new FixedClock(NOW);
  const queue = new InMemoryOutboxQueue();
  const devices = new InMemoryDeviceTokens();
  const directory = new FakeNotificationDirectory(devices);
  const sender = new FakeNotificationSender();
  const dispatcher = new OutboxDispatcher(
    queue,
    directory,
    devices,
    sender,
    sharedMushafIndex(),
    clock,
  );
  directory.students.set(STUDENT, 'عمر');
  directory.students.set(OTHER_STUDENT, 'زيد');
  directory.circles.set(CIRCLE, 'الفجر');
  const guardian = (accountId: string, tokens: string[], removed = false) => {
    directory.guardianships.push({ studentId: STUDENT, accountId, removed });
    for (const token of tokens) {
      void devices.register({ accountId, token, platform: 'ANDROID', lastSeenAt: NOW });
    }
  };
  return { clock, queue, devices, directory, sender, dispatcher, guardian };
}

describe('OutboxDispatcher', () => {
  let warn: jest.SpyInstance;
  beforeEach(() => {
    warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);
  });
  afterEach(() => {
    warn.mockRestore();
  });

  it('sends a recitation to every device of each active guardian and marks the event sent', async () => {
    const { queue, sender, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone', 'm-tablet']);
    guardian('father', ['f-phone']);
    const row = queue.add(recitationEvent(), NOW);

    await dispatcher.tick();

    expect(sender.sent).toEqual([
      {
        tokens: ['m-phone', 'm-tablet', 'f-phone'],
        message: {
          title: 'تسميع جديد لـ عمر',
          body: 'النبإ 1 إلى النبإ 40، التقييم: جيد جداً',
          data: { type: 'RECITATION_RECORDED', studentId: STUDENT, recitationId: RECITATION },
        },
      },
    ]);
    expect(row).toMatchObject({ sentAt: NOW, attempts: 0, claimedUntil: null });
  });

  it('sends an absence with the circle name, date and the session for the deep link', async () => {
    const { queue, sender, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone']);
    queue.add(absenceEvent(), NOW);

    await dispatcher.tick();

    expect(sender.sent).toEqual([
      {
        tokens: ['m-phone'],
        message: {
          title: 'غياب عمر',
          body: 'سُجّل غياب عمر عن حلقة الفجر بتاريخ 2026-11-04',
          data: { type: 'ABSENCE_RECORDED', studentId: STUDENT, sessionId: SESSION },
        },
      },
    ]);
  });

  it('a removed guardian receives nothing', async () => {
    const { queue, sender, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone']);
    guardian('former', ['x-phone'], true);
    queue.add(recitationEvent(), NOW);

    await dispatcher.tick();

    expect(sender.deliveries()).toEqual(['m-phone']);
  });

  it('no guardian device → nothing is sent and the event is marked sent', async () => {
    const { queue, sender, dispatcher, guardian } = setup();
    guardian('removed', ['x-phone'], true);
    const row = queue.add(recitationEvent(), NOW);

    await dispatcher.tick();

    expect(sender.sent).toEqual([]);
    expect(row.sentAt).toEqual(NOW);
  });

  it('a failed send increments attempts, keeps the event unsent and retries it next tick', async () => {
    const { queue, sender, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone']);
    const row = queue.add(recitationEvent(), NOW);
    sender.failWith = new Error('connect ETIMEDOUT');

    await dispatcher.tick();
    expect(row).toMatchObject({
      sentAt: null,
      attempts: 1,
      lastError: 'connect ETIMEDOUT',
      claimedUntil: null,
    });

    sender.failWith = null;
    await dispatcher.tick();
    expect(row).toMatchObject({ sentAt: NOW, attempts: 1 });
    expect(sender.deliveries()).toEqual(['m-phone']);
  });

  it('a device that fails while others succeed fails the event (retried for all devices)', async () => {
    const { queue, sender, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone', 'm-tablet']);
    const row = queue.add(recitationEvent(), NOW);
    sender.failing.add('m-tablet');

    await dispatcher.tick();

    expect(row).toMatchObject({ sentAt: null, attempts: 1 });
    expect(row.lastError).toBe('1 of 2 devices failed: messaging/internal-error');
  });

  it('an unregistered token is deleted and does not fail the event', async () => {
    const { queue, sender, devices, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone', 'm-old']);
    const row = queue.add(recitationEvent(), NOW);
    sender.unregistered.add('m-old');

    await dispatcher.tick();

    expect([...devices.rows.keys()]).toEqual(['m-phone']);
    expect(row.sentAt).toEqual(NOW);
  });

  it('gives up after 10 failed sends: the event is never claimed again', async () => {
    const { queue, sender, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone']);
    const row = queue.add(recitationEvent(), NOW);
    sender.failWith = new Error('unavailable');

    for (let i = 0; i < 10; i++) await dispatcher.tick();
    expect(row.attempts).toBe(10);
    expect(warn).toHaveBeenCalledTimes(1);
    expect(warn.mock.calls[0]?.[0]).toBe(`Gave up on outbox event ${row.id} after 10 attempts`);

    sender.failWith = null;
    await dispatcher.tick();
    expect(row).toMatchObject({ sentAt: null, attempts: 10 });
    expect(sender.sent).toEqual([]);
  });

  it('a failing event does not stop the others in the batch', async () => {
    const { queue, sender, directory, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone']);
    const unknown = '019a4f00-0000-7000-8000-0000000000ff';
    directory.guardianships.push({ studentId: unknown, accountId: 'mother', removed: false });
    const unknownStudent = queue.add(recitationEvent(unknown), NOW);
    const unreadable = queue.add(null, NOW);
    const fine = queue.add(recitationEvent(), NOW);

    await dispatcher.tick();

    expect(unknownStudent).toMatchObject({ attempts: 1, lastError: 'STUDENT_NOT_FOUND' });
    expect(unreadable).toMatchObject({ attempts: 1, lastError: 'UNREADABLE_PAYLOAD' });
    expect(fine.sentAt).toEqual(NOW);
    expect(sender.deliveries()).toEqual(['m-phone']);
  });

  it('claims at most 100 events per tick, oldest first', async () => {
    const { queue, dispatcher } = setup();
    const rows = Array.from({ length: 101 }, (_, i) =>
      queue.add(recitationEvent(OTHER_STUDENT), new Date(NOW.getTime() - (101 - i) * 1000)),
    );

    await dispatcher.tick();

    expect(rows.filter((r) => r.sentAt !== null)).toEqual(rows.slice(0, 100));
  });

  it('a tick while one is still running waits for it and sends nothing twice', async () => {
    const { queue, sender, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone']);
    queue.add(recitationEvent(), NOW);

    await Promise.all([dispatcher.tick(), dispatcher.tick()]);

    expect(sender.deliveries()).toEqual(['m-phone']);
  });

  it('claims with a lease, so a crashed dispatcher’s events are claimed again after it', async () => {
    const { queue, clock, sender, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone']);
    const row = queue.add(recitationEvent(), NOW);
    // Another dispatcher claimed the event and crashed before recording the outcome.
    await queue.claim({
      limit: 100,
      maxAttempts: 10,
      now: NOW,
      leaseUntil: new Date(NOW.getTime() + 300_000),
    });

    await dispatcher.tick();
    expect(sender.sent).toEqual([]);

    clock.set(new Date(NOW.getTime() + 300_000));
    await dispatcher.tick();
    expect(sender.deliveries()).toEqual(['m-phone']);
    expect(row.sentAt).toEqual(clock.now());
  });
});
