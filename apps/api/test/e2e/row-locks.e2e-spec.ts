import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import {
  CIRCLE_REPOSITORY,
  type CircleRepository,
} from '../../src/modules/circles/application/circle.repository.port';
import {
  MOSQUE_REPOSITORY,
  type MosqueRepository,
} from '../../src/modules/mosques/application/mosque.repository.port';
import { newId } from '../../src/shared/domain/ids';
import { createTestApp, type TestApp } from '../support/test-app';

type Outcome = 'finished' | 'blocked';

/**
 * Mosque and Circle writes never change a key, so their row locks are FOR NO KEY UPDATE: they
 * still serialize the writers of the row, but no longer hold up the inserts of rows that
 * reference it (each foreign key check takes FOR KEY SHARE on the referenced row).
 */
describe('mosque and circle row locks', () => {
  let t: TestApp;
  let txHost: TransactionHost<TransactionalAdapterPrisma>;
  let mosques: MosqueRepository;
  let circles: CircleRepository;
  let accountId: string;
  let mosqueId: string;
  let circleId: string;
  let seq = 0;

  beforeAll(async () => {
    t = await createTestApp();
    txHost = t.app.get<TransactionHost<TransactionalAdapterPrisma>>(TransactionHost);
    mosques = t.app.get(MOSQUE_REPOSITORY);
    circles = t.app.get(CIRCLE_REPOSITORY);
    accountId = (await t.prisma.account.create({ data: { id: newId(), phone: '+963944800000' } }))
      .id;
    mosqueId = (
      await t.prisma.mosque.create({
        data: { id: newId(), name: 'Mosque', managerAccountId: accountId, createdAt: new Date() },
      })
    ).id;
    circleId = (await insertCircle()).id;
  });
  afterAll(async () => {
    await t.close();
  });

  function insertCircle() {
    return t.prisma.circle.create({
      data: {
        id: newId(),
        mosqueId,
        name: `Circle ${++seq}`,
        teacherAccountId: accountId,
        scheduleDays: [0],
        createdAt: new Date(),
      },
    });
  }

  function insertSession() {
    return t.prisma.session.create({
      data: {
        id: newId(),
        circleId,
        mosqueId,
        date: `2026-12-${String(++seq).padStart(2, '0')}`,
        kind: 'EXTRA',
        openedBy: accountId,
        openedAt: new Date(),
      },
    });
  }

  async function lockWaits(): Promise<number> {
    const rows = await t.prisma.$queryRaw<{ waiting: bigint }[]>`
      SELECT count(*) AS "waiting" FROM pg_stat_activity
      WHERE datname = current_database() AND wait_event_type = 'Lock'`;
    return Number(rows[0]?.waiting ?? 0);
  }

  const pause = () => new Promise((resolve) => setTimeout(resolve, 10));

  /**
   * Holds `lock` in an open transaction and runs `other` meanwhile: `finished` when it completes
   * while the lock is held, `blocked` when it waits for the lock. The lock is then released.
   */
  async function whileLocked(
    lock: () => Promise<unknown>,
    other: () => Promise<unknown>,
  ): Promise<Outcome> {
    let release = (): void => undefined;
    const held = new Promise<void>((resolve) => (release = resolve));
    let locked = false;
    const holder = txHost.withTransaction(async () => {
      await lock();
      locked = true;
      await held;
    });
    while (!locked) await pause();

    let done = false;
    const work = other().then(() => {
      done = true;
    });
    let outcome: Outcome | null = null;
    for (let attempt = 0; attempt < 300 && outcome === null; attempt++) {
      if (done) outcome = 'finished';
      else if ((await lockWaits()) > 0) outcome = 'blocked';
      else await pause();
    }
    release();
    await holder;
    await work;
    if (outcome === null) throw new Error('the other statement neither finished nor waited');
    return outcome;
  }

  it('a locked mosque does not hold up a new circle in it', async () => {
    await expect(
      whileLocked(() => mosques.findByIdForUpdate(mosqueId), insertCircle),
    ).resolves.toBe('finished');
  });

  it('a locked circle does not hold up a new session of it', async () => {
    await expect(
      whileLocked(() => circles.findByIdForUpdate(circleId), insertSession),
    ).resolves.toBe('finished');
  });

  it('two writers of the same mosque or circle still wait for each other', async () => {
    const second = (lock: () => Promise<unknown>) => () => txHost.withTransaction(lock);
    await expect(
      whileLocked(
        () => mosques.findByIdForUpdate(mosqueId),
        second(() => mosques.findByIdForUpdate(mosqueId)),
      ),
    ).resolves.toBe('blocked');
    await expect(
      whileLocked(
        () => circles.findByIdForUpdate(circleId),
        second(() => circles.findByIdForUpdate(circleId)),
      ),
    ).resolves.toBe('blocked');
  });
});
