import type { DomainError } from '../domain/domain-error';
import type { AccessReadPort } from './access-read.port';
import { AccessPolicy } from './access-policy';

class FakeAccessRead implements AccessReadPort {
  constructor(private readonly admins: string[] = []) {}
  async isPlatformAdmin(accountId: string): Promise<boolean> {
    return this.admins.includes(accountId);
  }
}

const admin = { accountId: 'admin' };
const someone = { accountId: 'someone' };

async function expectNotAllowed(promise: Promise<unknown>): Promise<void> {
  await expect(promise).rejects.toMatchObject<Partial<DomainError>>({
    code: 'NOT_ALLOWED',
    kind: 'forbidden',
  });
}

describe('AccessPolicy', () => {
  const policy = new AccessPolicy(new FakeAccessRead(['admin']));

  it('lets a platform admin pass assertPlatformAdmin', async () => {
    await expect(policy.assertPlatformAdmin(admin)).resolves.toBeUndefined();
  });

  it('rejects a non-admin with NOT_ALLOWED', async () => {
    await expectNotAllowed(policy.assertPlatformAdmin(someone));
  });

  it.each([admin, someone])('denies rules not backed by data yet (%o)', async (actor) => {
    await expectNotAllowed(policy.assertManagerOf(actor, 'mosque'));
    await expectNotAllowed(policy.assertCanTeach(actor, 'circle'));
    await expectNotAllowed(policy.assertCanViewStudent(actor, 'student'));
    await expect(
      policy.canViewRecord(actor, { studentId: 'student', mosqueId: 'mosque' }),
    ).resolves.toBe(false);
  });
});
