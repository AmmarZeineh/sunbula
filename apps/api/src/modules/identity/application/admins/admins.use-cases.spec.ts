jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { FixedClock } from '../../../../../test/support/fixed-clock';
import {
  InMemoryAccounts,
  InMemoryInvites,
  InMemoryRefreshTokens,
} from '../../../../../test/support/identity-fakes';
import { FakeAccessRead } from '../../../../../test/support/mosque-fakes';
import { AccessPolicy } from '../../../../shared/application/access-policy';
import { PhoneNumber } from '../../../../shared/domain/phone-number';
import { IssueInviteService } from '../issue-invite.service';
import { AddAdminUseCase } from './add-admin.use-case';
import { ListAdminsUseCase } from './list-admins.use-case';
import { ReissueAdminInviteUseCase } from './reissue-admin-invite.use-case';
import { RevokeAdminUseCase } from './revoke-admin.use-case';

function setup() {
  const accounts = new InMemoryAccounts();
  const invites = new InMemoryInvites();
  const tokens = new InMemoryRefreshTokens();
  const clock = new FixedClock(new Date('2026-11-12T10:00:00Z'));
  const owner = accounts.add(PhoneNumber.parse('+963944000001'), 'hashed:pw');
  owner.rename('Owner');
  owner.makeOwnerAdmin();
  const admin = accounts.add(PhoneNumber.parse('+963944000002'), 'hashed:pw');
  admin.rename('Zaid');
  admin.promoteToPlatformAdmin();
  const access = new AccessPolicy(new FakeAccessRead([owner.id, admin.id]));
  const issuer = new IssueInviteService(accounts, invites, { invitePepper: 'pepper' }, clock);
  return {
    accounts,
    invites,
    tokens,
    owner,
    admin,
    list: new ListAdminsUseCase(access, accounts),
    add: new AddAdminUseCase(access, accounts, issuer),
    reissue: new ReissueAdminInviteUseCase(access, accounts, issuer),
    revoke: new RevokeAdminUseCase(access, accounts, tokens, clock),
  };
}

const codeOf = (promise: Promise<unknown>) =>
  promise.then(
    () => 'resolved',
    (e: { code?: string }) => e.code,
  );

describe('admins', () => {
  it('list puts the owner first, then by name', async () => {
    const { list, add, admin, owner } = setup();
    await add.execute({ accountId: admin.id }, { phone: '0944 000 003', fullName: 'Ahmad' });
    const admins = await list.execute({ accountId: admin.id });
    expect(admins.map((a) => a.fullName)).toEqual(['Owner', 'Ahmad', 'Zaid']);
    expect(admins[0]).toMatchObject({ accountId: owner.id, isOwner: true, hasPassword: true });
    expect(admins[1]).toMatchObject({ isOwner: false, hasPassword: false });
  });

  it('non-admins are refused', async () => {
    const { list, accounts } = setup();
    const teacher = accounts.add(PhoneNumber.parse('+963944000009'), 'hashed:pw');
    expect(await codeOf(list.execute({ accountId: teacher.id }))).toBe('NOT_ALLOWED');
  });

  it('add-admin issues an ADMIN invite only without a password', async () => {
    const { add, admin, accounts } = setup();
    const created = await add.execute(
      { accountId: admin.id },
      { phone: '0944 000 003', fullName: ' Ahmad ' },
    );
    expect(created.admin).toMatchObject({ fullName: 'Ahmad', isOwner: false, hasPassword: false });
    expect(created.invite?.message).toContain('افتح لوحة إدارة سنبلة');
    expect((await accounts.findByPhone(PhoneNumber.parse('+963944000003')))?.isPlatformAdmin).toBe(
      true,
    );
  });

  it('add-admin promotes an existing teacher and keeps the role', async () => {
    const { add, admin, accounts } = setup();
    const teacher = accounts.add(PhoneNumber.parse('+963944000004'), 'hashed:pw');
    teacher.rename('Bilal');
    const created = await add.execute(
      { accountId: admin.id },
      { phone: '+963944000004', fullName: 'Ignored' },
    );
    expect(created.invite).toBeUndefined();
    expect(created.admin).toMatchObject({ accountId: teacher.id, fullName: 'Bilal' });
    expect(teacher.isPlatformAdmin).toBe(true);
    expect(accounts.lockedIds).toContain(teacher.id);
  });

  it('add-admin on an admin is ALREADY_ADMIN', async () => {
    const { add, admin } = setup();
    expect(
      await codeOf(add.execute({ accountId: admin.id }, { phone: '+963944000001', fullName: 'X' })),
    ).toBe('ALREADY_ADMIN');
  });

  it('reissue gives an admin a new ADMIN code', async () => {
    const { reissue, owner, admin } = setup();
    const invite = await reissue.execute({ accountId: owner.id }, admin.id);
    expect(invite.message).toContain('افتح لوحة إدارة سنبلة');
  });

  it('reissue refuses the owner', async () => {
    const { reissue, owner, admin } = setup();
    expect(await codeOf(reissue.execute({ accountId: admin.id }, owner.id))).toBe('OWNER_ADMIN');
  });

  it('reissue of a non-admin is ACCOUNT_NOT_FOUND', async () => {
    const { reissue, admin, accounts } = setup();
    const teacher = accounts.add(PhoneNumber.parse('+963944000009'));
    expect(await codeOf(reissue.execute({ accountId: admin.id }, teacher.id))).toBe(
      'ACCOUNT_NOT_FOUND',
    );
  });

  it('revoke refuses self', async () => {
    const { revoke, admin } = setup();
    expect(await codeOf(revoke.execute({ accountId: admin.id }, admin.id))).toBe(
      'CANNOT_REVOKE_SELF',
    );
  });

  it('revoke refuses the owner', async () => {
    const { revoke, owner, admin } = setup();
    expect(await codeOf(revoke.execute({ accountId: admin.id }, owner.id))).toBe('OWNER_ADMIN');
    expect(owner.isPlatformAdmin).toBe(true);
  });

  it('revoke demotes the admin and revokes refresh tokens', async () => {
    const { revoke, owner, admin, tokens } = setup();
    const live = (accountId: string) => ({
      id: `t-${accountId}`,
      accountId,
      family: `f-${accountId}`,
      tokenHash: `h-${accountId}`,
      expiresAt: new Date('2027-01-01T00:00:00Z'),
      rotatedAt: null,
      revokedAt: null,
    });
    await tokens.create(live(admin.id));
    await tokens.create(live(owner.id));
    await revoke.execute({ accountId: owner.id }, admin.id);
    expect(admin.isPlatformAdmin).toBe(false);
    expect(tokens.rows.find((r) => r.accountId === admin.id)?.revokedAt).not.toBeNull();
    expect(tokens.rows.find((r) => r.accountId === owner.id)?.revokedAt).toBeNull();
  });
});
