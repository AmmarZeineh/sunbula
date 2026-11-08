jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { FixedClock } from '../../../../test/support/fixed-clock';
import { InMemoryAccounts, InMemoryInvites } from '../../../../test/support/identity-fakes';
import { FakeAccessRead } from '../../../../test/support/mosque-fakes';
import { AccessPolicy } from '../../../shared/application/access-policy';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { InviteCode } from '../domain/invite-code';
import { AdminIssueInviteUseCase } from './admin-issue-invite.use-case';
import { IssueInviteService } from './issue-invite.service';

const UNKNOWN_ID = '019a4f00-0000-7000-8000-000000000000';

function setup() {
  const accounts = new InMemoryAccounts();
  const invites = new InMemoryInvites();
  const clock = new FixedClock(new Date('2026-11-08T10:00:00Z'));
  const admin = accounts.add(PhoneNumber.parse('+963944000001'), 'hashed:pw');
  admin.promoteToPlatformAdmin();
  const otherAdmin = accounts.add(PhoneNumber.parse('+963944000009'), 'hashed:pw');
  otherAdmin.promoteToPlatformAdmin();
  const access = new AccessPolicy(new FakeAccessRead([admin.id, otherAdmin.id]));
  const issuer = new IssueInviteService(
    accounts,
    invites,
    { invitePepper: 'pepper', appDownloadUrl: 'https://sunbula.example/app' },
    clock,
  );
  const useCase = new AdminIssueInviteUseCase(access, accounts, issuer);
  return { accounts, invites, admin, otherAdmin, useCase };
}

describe('AdminIssueInviteUseCase', () => {
  it('issues an invite for a passwordless account, revoking its open one, under its lock', async () => {
    const { accounts, invites, admin, useCase } = setup();
    const target = accounts.add(PhoneNumber.parse('+963944000002'));

    const first = await useCase.execute({ accountId: admin.id }, target.id);
    const second = await useCase.execute({ accountId: admin.id }, target.id);

    expect(second.whatsappUrl).toContain('https://wa.me/963944000002?');
    const open = await invites.findActiveByAccount(target.id);
    expect(open?.codeHash).toBe(InviteCode.hash(second.code, 'pepper'));
    expect(open?.issuedBy).toBe(admin.id);
    const old = await invites.findByCodeHash(InviteCode.hash(first.code, 'pepper'));
    expect(old?.revokedAt).not.toBeNull();
    expect(accounts.lockedIds).toContain(target.id);
  });

  it('issues an invite for an account with a password (a lost-access reset)', async () => {
    const { accounts, invites, admin, useCase } = setup();
    const target = accounts.add(PhoneNumber.parse('+963944000003'), 'hashed:old');

    const issued = await useCase.execute({ accountId: admin.id }, target.id);

    expect((await invites.findActiveByAccount(target.id))?.codeHash).toBe(
      InviteCode.hash(issued.code, 'pepper'),
    );
  });

  it('refuses a caller who is not a platform admin with NOT_ALLOWED', async () => {
    const { accounts, invites, useCase } = setup();
    const caller = accounts.add(PhoneNumber.parse('+963944000004'), 'hashed:pw');
    const target = accounts.add(PhoneNumber.parse('+963944000005'));

    await expect(useCase.execute({ accountId: caller.id }, target.id)).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
      kind: 'forbidden',
    });
    expect(await invites.findActiveByAccount(target.id)).toBeNull();
  });

  it('refuses a platform admin target, itself included, with NOT_ALLOWED', async () => {
    const { invites, admin, otherAdmin, useCase } = setup();
    for (const target of [otherAdmin.id, admin.id]) {
      await expect(useCase.execute({ accountId: admin.id }, target)).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
        kind: 'forbidden',
      });
      expect(await invites.findActiveByAccount(target)).toBeNull();
    }
  });

  it('answers ACCOUNT_NOT_FOUND for an unknown account', async () => {
    const { admin, useCase } = setup();
    await expect(useCase.execute({ accountId: admin.id }, UNKNOWN_ID)).rejects.toMatchObject({
      code: 'ACCOUNT_NOT_FOUND',
      kind: 'not_found',
    });
  });
});
