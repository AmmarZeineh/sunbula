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

const recitationEvent = (studentId = STUDENT, recitationId = RECITATION): OutboxEvent => ({
  type: 'RECITATION_RECORDED',
  payload: {
    recitationId,
    studentId,
    circleId: CIRCLE,
    from: { surah: 78, ayah: 1 },
    to: { surah: 78, ayah: 40 },
    grade: 'VERY_GOOD',
    date: '2026-11-04',
  },
});

const later = (ms: number) => new Date(NOW.getTime() + ms);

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
  /** A dispatcher over the same outbox, as on another API instance. */
  const dispatcherWith = (s: FakeNotificationSender) =>
    new OutboxDispatcher(queue, directory, devices, s, sharedMushafIndex(), clock);
  const dispatcher = dispatcherWith(sender);
  directory.students.set(STUDENT, { fullName: 'عمر', gender: 'MALE' });
  directory.students.set(OTHER_STUDENT, { fullName: 'زيد', gender: 'MALE' });
  directory.circles.set(CIRCLE, 'الفجر');
  const guardian = (accountId: string, tokens: string[], removed = false) => {
    directory.guardianships.push({ studentId: STUDENT, accountId, removed });
    for (const token of tokens) {
      void devices.register({ accountId, token, platform: 'ANDROID', lastSeenAt: NOW });
    }
  };
  return { clock, queue, devices, directory, sender, dispatcher, dispatcherWith, guardian };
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
          title: 'عمر',
          body: 'سمّع عمر اليوم النبإ ١ إلى ٤٠، التقدير: جيد جدًا',
          data: { type: 'RECITATION_RECORDED', studentId: STUDENT, recitationId: RECITATION },
        },
      },
    ]);
    expect(row).toMatchObject({ sentAt: NOW, attempts: 0, claimToken: null, claimedUntil: null });
  });

  it('sends an absence with the circle name and the session for the deep link', async () => {
    const { queue, sender, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone']);
    queue.add(absenceEvent(), NOW);

    await dispatcher.tick();

    expect(sender.sent).toEqual([
      {
        tokens: ['m-phone'],
        message: {
          title: 'عمر',
          body: 'غاب عمر اليوم عن الفجر',
          data: { type: 'ABSENCE_RECORDED', studentId: STUDENT, sessionId: SESSION },
        },
      },
    ]);
  });

  it('reads the gender at send time and judges "today" in Damascus at dispatch', async () => {
    const { clock, queue, sender, directory, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone']);
    queue.add(recitationEvent(), NOW);
    queue.add(absenceEvent(), NOW);
    directory.students.set(STUDENT, { fullName: 'مريم', gender: 'FEMALE' });
    // 21:30 UTC on 4 November is already 5 November in Damascus.
    clock.set(new Date('2026-11-04T21:30:00Z'));

    await dispatcher.tick();

    expect(sender.sent.map((s) => s.message.body)).toEqual([
      'سمّعت مريم يوم ٤ نوفمبر النبإ ١ إلى ٤٠، التقدير: جيد جدًا',
      'غابت مريم يوم ٤ نوفمبر عن الفجر',
    ]);
  });

  it('a student without a gender gets the neutral text', async () => {
    const { queue, sender, directory, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone']);
    directory.students.set(STUDENT, { fullName: 'عمر', gender: null });
    queue.add(recitationEvent(), NOW);
    queue.add(absenceEvent(), NOW);

    await dispatcher.tick();

    expect(sender.sent.map(({ message: { title, body } }) => ({ title, body }))).toEqual([
      { title: 'تسميع جديد لـ عمر', body: 'النبإ ١ إلى ٤٠، التقدير: جيد جدًا' },
      { title: 'عمر', body: 'سُجّل غياب عمر عن الفجر' },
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

  it('a failed send increments attempts, keeps the event unsent and retries it after 10 s', async () => {
    const { clock, queue, sender, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone']);
    const row = queue.add(recitationEvent(), NOW);
    sender.failWith = new Error('connect ETIMEDOUT');

    await dispatcher.tick();
    expect(row).toMatchObject({
      sentAt: null,
      attempts: 1,
      lastError: 'connect ETIMEDOUT',
      claimToken: null,
      claimedUntil: null,
      nextAttemptAt: later(10_000),
    });

    sender.failWith = null;
    clock.set(later(9_999));
    await dispatcher.tick();
    expect(sender.sent).toEqual([]);

    clock.set(later(10_000));
    await dispatcher.tick();
    expect(row).toMatchObject({ sentAt: later(10_000), attempts: 1 });
    expect(sender.deliveries()).toEqual(['m-phone']);
  });

  it('backs off exponentially between retries: 10 s, 20 s, 40 s …', async () => {
    const { clock, queue, sender, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone']);
    const row = queue.add(recitationEvent(), NOW);
    sender.failWith = new Error('unavailable');

    const waits: number[] = [];
    for (let i = 0; i < 4; i++) {
      await dispatcher.tick();
      const next = row.nextAttemptAt;
      if (next === null) throw new Error('no retry scheduled');
      waits.push(next.getTime() - clock.now().getTime());
      clock.set(next);
    }
    expect(waits).toEqual([10_000, 20_000, 40_000, 80_000]);
    expect(row.attempts).toBe(4);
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
    const { clock, queue, sender, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone']);
    const row = queue.add(recitationEvent(), NOW);
    sender.failWith = new Error('unavailable');

    for (let i = 0; i < 10; i++) {
      await dispatcher.tick();
      if (row.nextAttemptAt) clock.set(row.nextAttemptAt);
    }
    expect(row.attempts).toBe(10);
    expect(warn).toHaveBeenCalledTimes(1);
    expect(warn.mock.calls[0]?.[0]).toBe(
      `Gave up on outbox event ${row.id} after 10 attempts: unavailable`,
    );

    sender.failWith = null;
    clock.set(later(24 * 3_600_000));
    await dispatcher.tick();
    expect(row).toMatchObject({ sentAt: null, attempts: 10 });
    expect(sender.sent).toEqual([]);
  });

  it('an error a retry cannot fix gives up at once; it does not stop the others in the batch', async () => {
    const { queue, sender, directory, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone']);
    const unknown = '019a4f00-0000-7000-8000-0000000000ff';
    directory.guardianships.push({ studentId: unknown, accountId: 'mother', removed: false });
    const unknownStudent = queue.add(recitationEvent(unknown), NOW);
    const unreadable = queue.add(null, NOW);
    const fine = queue.add(recitationEvent(), NOW);

    await dispatcher.tick();

    expect(unknownStudent).toMatchObject({
      sentAt: null,
      attempts: 10,
      lastError: 'STUDENT_NOT_FOUND',
      claimToken: null,
    });
    expect(unreadable).toMatchObject({
      sentAt: null,
      attempts: 10,
      lastError: 'UNREADABLE_PAYLOAD',
    });
    expect(fine.sentAt).toEqual(NOW);
    expect(sender.deliveries()).toEqual(['m-phone']);
    expect(warn.mock.calls.map((c) => c[0])).toEqual([
      `Gave up on outbox event ${unknownStudent.id} after 1 attempt: STUDENT_NOT_FOUND`,
      `Gave up on outbox event ${unreadable.id} after 1 attempt: UNREADABLE_PAYLOAD`,
    ]);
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
      claimToken: 'crashed',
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

  it('starts no send in the last 2 minutes of its lease and releases the rest: no event goes out twice', async () => {
    const { clock, queue, sender, dispatcher, dispatcherWith, guardian } = setup();
    guardian('mother', ['m-phone']);
    const ids = Array.from(
      { length: 100 },
      (_, i) => `019a4f00-0000-7000-8000-${String(i).padStart(12, '0')}`,
    );
    const rows = ids.map((id, i) => queue.add(recitationEvent(STUDENT, id), later(-100_000 + i)));
    const otherSender = new FakeNotificationSender();
    const other = dispatcherWith(otherSender);
    // Each send takes 80 s (firebase-admin's worst case is about that); meanwhile the other
    // instance keeps ticking.
    sender.duringSend = async () => {
      clock.set(new Date(clock.now().getTime() + 80_000));
      await other.tick();
    };

    await dispatcher.tick();
    // Lease 5 min: sends start at 0, 80 s and 160 s; at 240 s less than 2 min of it are left.
    expect(sender.sent).toHaveLength(3);
    expect(rows.slice(3).every((r) => r.claimToken === null && r.sentAt === null)).toBe(true);

    await other.tick();
    const sentIds = [...sender.sent, ...otherSender.sent].map(
      (s) => s.message.data['recitationId'],
    );
    expect(sentIds.sort()).toEqual([...ids].sort());
    expect(rows.every((r) => r.sentAt !== null)).toBe(true);
  });

  it('an outcome recorded after the lease ran out and another dispatcher claimed the event is ignored', async () => {
    const { clock, queue, sender, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone']);
    const row = queue.add(recitationEvent(), NOW);
    sender.duringSend = async () => {
      // The send outlived the lease; another instance claimed the event meanwhile.
      clock.set(later(301_000));
      await queue.claim({
        claimToken: 'other',
        limit: 100,
        maxAttempts: 10,
        now: clock.now(),
        leaseUntil: later(601_000),
      });
    };

    await dispatcher.tick();

    expect(row).toMatchObject({
      sentAt: null,
      attempts: 0,
      claimToken: 'other',
      claimedUntil: later(601_000),
    });
    expect(warn.mock.calls.map((c) => c[0])).toEqual([
      `Outbox event ${row.id} was claimed by another dispatcher before its outcome was recorded`,
    ]);
  });

  it('drain() lets the send in flight finish and be recorded, releases the rest, and stops ticking', async () => {
    const { queue, sender, dispatcher, guardian } = setup();
    guardian('mother', ['m-phone']);
    const first = queue.add(recitationEvent(STUDENT, RECITATION), NOW);
    const second = queue.add(recitationEvent(STUDENT, SESSION), later(1));
    let finishSend: () => void = () => undefined;
    sender.duringSend = () => new Promise<void>((resolve) => (finishSend = resolve));

    const tick = dispatcher.tick();
    await new Promise((resolve) => setImmediate(resolve));
    let drained = false;
    const draining = dispatcher.drain().then(() => (drained = true));
    await new Promise((resolve) => setImmediate(resolve));
    expect(drained).toBe(false);

    finishSend();
    await draining;
    await tick;
    expect(first).toMatchObject({ sentAt: NOW, claimToken: null });
    expect(second).toMatchObject({ sentAt: null, claimToken: null, claimedUntil: null });
    expect(sender.sent).toHaveLength(1);

    await dispatcher.tick();
    expect(sender.sent).toHaveLength(1);
  });
});
