import type { DomainError } from '../domain/domain-error';
import type { AccessReadPort, MosqueAccessStatus } from './access-read.port';
import { AccessPolicy } from './access-policy';

interface FakeMosque {
  managerAccountId: string;
  status: MosqueAccessStatus;
}

class FakeAccessRead implements AccessReadPort {
  constructor(
    private readonly admins: string[] = [],
    private readonly mosques: Record<string, FakeMosque> = {},
  ) {}
  async isPlatformAdmin(accountId: string): Promise<boolean> {
    return this.admins.includes(accountId);
  }
  async managerOf(mosqueId: string): Promise<string | null> {
    return this.mosques[mosqueId]?.managerAccountId ?? null;
  }
  async mosqueStatus(mosqueId: string): Promise<MosqueAccessStatus | null> {
    return this.mosques[mosqueId]?.status ?? null;
  }
}

const admin = { accountId: 'admin' };
const someone = { accountId: 'someone' };
const manager = { accountId: 'manager' };

async function expectNotAllowed(promise: Promise<unknown>): Promise<void> {
  await expect(promise).rejects.toMatchObject<Partial<DomainError>>({
    code: 'NOT_ALLOWED',
    kind: 'forbidden',
  });
}

async function expectMosqueNotFound(promise: Promise<unknown>): Promise<void> {
  await expect(promise).rejects.toMatchObject<Partial<DomainError>>({
    code: 'MOSQUE_NOT_FOUND',
    kind: 'not_found',
  });
}

describe('AccessPolicy', () => {
  const policy = new AccessPolicy(
    new FakeAccessRead(['admin'], {
      active: { managerAccountId: 'manager', status: 'ACTIVE' },
      deactivated: { managerAccountId: 'manager', status: 'DEACTIVATED' },
    }),
  );

  it('lets a platform admin pass assertPlatformAdmin', async () => {
    await expect(policy.assertPlatformAdmin(admin)).resolves.toBeUndefined();
  });

  it('rejects a non-admin with NOT_ALLOWED', async () => {
    await expectNotAllowed(policy.assertPlatformAdmin(someone));
  });

  describe('assertManagerOf', () => {
    it('lets the current manager pass, also while the mosque is deactivated (reads)', async () => {
      await expect(policy.assertManagerOf(manager, 'active')).resolves.toBeUndefined();
      await expect(policy.assertManagerOf(manager, 'deactivated')).resolves.toBeUndefined();
    });

    it.each([someone, admin])('rejects a non-manager with NOT_ALLOWED (%o)', async (actor) => {
      await expectNotAllowed(policy.assertManagerOf(actor, 'active'));
    });

    it('answers MOSQUE_NOT_FOUND for an unknown mosque', async () => {
      await expectMosqueNotFound(policy.assertManagerOf(manager, 'missing'));
    });
  });

  describe('assertMosqueWritable', () => {
    it('passes for an active mosque', async () => {
      await expect(policy.assertMosqueWritable('active')).resolves.toBeUndefined();
    });

    it('rejects a deactivated mosque with 409 MOSQUE_DEACTIVATED', async () => {
      await expect(policy.assertMosqueWritable('deactivated')).rejects.toMatchObject<
        Partial<DomainError>
      >({ code: 'MOSQUE_DEACTIVATED', kind: 'conflict' });
    });

    it('answers MOSQUE_NOT_FOUND for an unknown mosque', async () => {
      await expectMosqueNotFound(policy.assertMosqueWritable('missing'));
    });
  });

  it.each([admin, someone, manager])('denies rules not backed by data yet (%o)', async (actor) => {
    await expectNotAllowed(policy.assertCanTeach(actor, 'circle'));
    await expectNotAllowed(policy.assertCanViewStudent(actor, 'student'));
    await expect(
      policy.canViewRecord(actor, { studentId: 'student', mosqueId: 'active' }),
    ).resolves.toBe(false);
  });
});
