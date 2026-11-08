import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { FixedClock } from '../support/fixed-clock';
import { PhoneNumber } from '../../src/shared/domain/phone-number';
import {
  ACCOUNT_REPOSITORY,
  type AccountRepository,
} from '../../src/modules/identity/application/account.repository.port';
import {
  INVITE_REPOSITORY,
  type InviteRepository,
} from '../../src/modules/identity/application/invite.repository.port';
import { Invite } from '../../src/modules/identity/domain/invite';
import { InviteCode } from '../../src/modules/identity/domain/invite-code';
import { createTestApp, type TestApp } from '../support/test-app';

describe('identity repositories', () => {
  let t: TestApp;
  let accounts: AccountRepository;
  let invites: InviteRepository;
  beforeAll(async () => {
    t = await createTestApp();
    accounts = t.app.get(ACCOUNT_REPOSITORY);
    invites = t.app.get(INVITE_REPOSITORY);
  });
  afterAll(async () => {
    await t.close();
  });

  it('upsertByPhone is idempotent across phone formats', async () => {
    const a = await accounts.upsertByPhone(PhoneNumber.parse('0944 123 456'));
    const b = await accounts.upsertByPhone(PhoneNumber.parse('+963 944 123 456'));
    expect(b.id).toBe(a.id);
    expect(a.passwordHash).toBeNull();
    expect(await t.prisma.account.count({ where: { phone: '+963944123456' } })).toBe(1);
  });

  it('upsertByPhone waits for a concurrent insert of the same new phone and returns that account', async () => {
    const txHost = t.app.get<TransactionHost<TransactionalAdapterPrisma>>(TransactionHost);
    const phone = PhoneNumber.parse('0944 123 470');
    let release = (): void => undefined;
    const held = new Promise<void>((resolve) => (release = resolve));
    let firstId: string | null = null;
    // The first transaction inserts the phone and stays open, so its row is not committed yet.
    const first = txHost.withTransaction(async () => {
      firstId = (await accounts.upsertByPhone(phone)).id;
      await held;
    });
    await until(async () => firstId !== null);
    const second = txHost.withTransaction(() => accounts.upsertByPhone(phone));
    // The second one blocks on the phone's unique index until the first commits.
    await until(async () => (await lockWaits()) > 0);
    release();
    await first;
    expect((await second).id).toBe(firstId);
    expect(await t.prisma.account.count({ where: { phone: phone.e164 } })).toBe(1);
  });

  async function lockWaits(): Promise<number> {
    const rows = await t.prisma.$queryRaw<{ waiting: bigint }[]>`
      SELECT count(*) AS "waiting" FROM pg_stat_activity
      WHERE datname = current_database() AND wait_event_type = 'Lock'`;
    return Number(rows[0]?.waiting ?? 0);
  }

  async function until(condition: () => Promise<boolean>): Promise<void> {
    for (let attempt = 0; attempt < 200; attempt++) {
      if (await condition()) return;
      await new Promise((resolve) => setTimeout(resolve, 10));
    }
    throw new Error('condition not reached');
  }

  it('saves the password hash and finds by phone and id', async () => {
    const acc = await accounts.upsertByPhone(PhoneNumber.parse('0944 123 457'));
    acc.setPasswordHash('hash');
    await accounts.save(acc);
    expect((await accounts.findById(acc.id))?.passwordHash).toBe('hash');
    expect((await accounts.findByPhone(PhoneNumber.parse('0944123457')))?.id).toBe(acc.id);
    expect(await accounts.findById('00000000-0000-7000-8000-000000000000')).toBeNull();
  });

  it('saves the name and finds several accounts by id, skipping unknown and malformed ids', async () => {
    const a = await accounts.upsertByPhone(PhoneNumber.parse('0944 123 458'));
    const b = await accounts.upsertByPhone(PhoneNumber.parse('0944 123 459'));
    expect(a.fullName).toBeNull();
    a.rename('Ahmad Khalil');
    await accounts.save(a);
    const found = await accounts.findByIds([
      a.id,
      b.id,
      '019a4f00-0000-7000-8000-000000000000',
      'not-a-uuid',
    ]);
    expect(found.map((x) => [x.id, x.fullName]).sort()).toEqual(
      [
        [a.id, 'Ahmad Khalil'],
        [b.id, null],
      ].sort(),
    );
    expect(await accounts.findByIds([])).toEqual([]);
  });

  it('saves invites, finds by hash, and revokeAllForAccount revokes only open ones', async () => {
    const clock = new FixedClock(new Date('2026-01-01T10:00:00Z'));
    const acc = await accounts.upsertByPhone(PhoneNumber.parse('0944 123 458'));
    const first = Invite.issue(acc.id, acc.id, clock, 'p');
    const second = Invite.issue(acc.id, acc.id, clock, 'p');
    second.invite.redeem(InviteCode.hash(second.plainCode, 'p'), clock);
    await invites.save(first.invite);
    await invites.save(second.invite);

    const found = await invites.findByCodeHash(first.invite.codeHash);
    expect(found?.id).toBe(first.invite.id);
    expect((await invites.findActiveByAccount(acc.id))?.id).toBe(first.invite.id);

    first.invite.registerFailure();
    await invites.save(first.invite);
    expect((await invites.findByCodeHash(first.invite.codeHash))?.failedAttempts).toBe(1);

    const at = new Date('2026-01-02T00:00:00Z');
    await invites.revokeAllForAccount(acc.id, at);
    expect(await invites.findActiveByAccount(acc.id)).toBeNull();
    expect((await invites.findByCodeHash(first.invite.codeHash))?.revokedAt).toEqual(at);
    const used = await invites.findByCodeHash(second.invite.codeHash);
    expect(used?.revokedAt).toBeNull();
    expect(used?.usedAt).not.toBeNull();
  });
});
