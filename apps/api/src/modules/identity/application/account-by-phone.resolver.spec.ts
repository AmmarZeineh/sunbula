jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { FixedClock } from '../../../../test/support/fixed-clock';
import { InMemoryAccounts, InMemoryInvites } from '../../../../test/support/identity-fakes';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { AccountByPhoneResolver } from './account-by-phone.resolver';
import { IssueInviteService } from './issue-invite.service';

function setup() {
  const accounts = new InMemoryAccounts();
  const invites = new InMemoryInvites();
  const issue = new IssueInviteService(
    accounts,
    invites,
    { invitePepper: 'pepper', appDownloadUrl: 'https://sunbula.example/app' },
    new FixedClock(new Date('2026-11-07T10:00:00Z')),
  );
  return { accounts, invites, issue, resolver: new AccountByPhoneResolver(accounts, issue) };
}

const phone = PhoneNumber.parse('+963944000700');
const person = { phone, name: 'Ahmad Khalil' };

describe('AccountByPhoneResolver', () => {
  it('invites a passwordless account when no policy is given (platform admin path)', async () => {
    const { resolver } = setup();
    const resolved = await resolver.resolve(person, 'admin');
    expect(resolved.invite?.code).toEqual(expect.any(String));
    expect(resolved).not.toHaveProperty('inviteWithheld');
  });

  it('invites when the policy allows it, asking with the account id', async () => {
    const { resolver } = setup();
    const mayIssueInvite = jest.fn(async () => true);
    const resolved = await resolver.resolve(person, 'teacher', { mayIssueInvite });
    expect(mayIssueInvite).toHaveBeenCalledWith(resolved.accountId);
    expect(resolved.invite).toBeDefined();
  });

  it('withholds the code and keeps the open invite when the policy refuses', async () => {
    const { resolver, accounts, issue, invites } = setup();
    const account = accounts.add(phone);
    await issue.issue(account.id, 'admin');
    const before = await invites.findActiveByAccount(account.id);
    const resolved = await resolver.resolve(person, 'teacher', {
      mayIssueInvite: async () => false,
    });
    expect(resolved).toEqual({ accountId: account.id, inviteWithheld: true });
    expect((await invites.findActiveByAccount(account.id))?.id).toBe(before?.id);
  });

  it('locks the account row before deciding', async () => {
    const { resolver, accounts } = setup();
    const resolved = await resolver.resolve(person, 'teacher', {
      mayIssueInvite: async () => false,
    });
    expect(accounts.lockedIds).toEqual([resolved.accountId]);
  });

  it('never asks for an account with a password', async () => {
    const { resolver, accounts } = setup();
    accounts.add(phone, 'hashed:pw');
    const mayIssueInvite = jest.fn(async () => false);
    expect(await resolver.resolve(person, 'teacher', { mayIssueInvite })).not.toHaveProperty(
      'inviteWithheld',
    );
    expect(mayIssueInvite).not.toHaveBeenCalled();
  });

  describe('name ownership', () => {
    it('names a new account with the trimmed name', async () => {
      const { resolver, accounts } = setup();
      const resolved = await resolver.resolve({ phone, name: '  Ahmad Khalil ' }, 'admin');
      expect((await accounts.findById(resolved.accountId))?.fullName).toBe('Ahmad Khalil');
    });

    it("never overwrites an existing account's name", async () => {
      const { resolver, accounts } = setup();
      const account = accounts.add(phone, 'hashed:pw');
      account.rename('Ahmad Khalil');
      await resolver.resolve({ phone, name: 'Someone Else' }, 'teacher');
      expect((await accounts.findById(account.id))?.fullName).toBe('Ahmad Khalil');
    });

    it('fills in the name of an existing account that has none', async () => {
      const { resolver, accounts } = setup();
      const account = accounts.add(phone, 'hashed:pw');
      await resolver.resolve(person, 'teacher');
      expect((await accounts.findById(account.id))?.fullName).toBe('Ahmad Khalil');
    });

    it('fills in a missing name even when the invite is withheld', async () => {
      const { resolver, accounts } = setup();
      const account = accounts.add(phone);
      await resolver.resolve(person, 'teacher', { mayIssueInvite: async () => false });
      expect((await accounts.findById(account.id))?.fullName).toBe('Ahmad Khalil');
    });

    it.each([
      ['empty', '  '],
      ['121 characters', 'a'.repeat(121)],
    ])('rejects a %s name before creating the account', async (_label, name) => {
      const { resolver, accounts } = setup();
      await expect(resolver.resolve({ phone, name }, 'admin')).rejects.toMatchObject({
        code: 'INVALID_NAME',
      });
      expect(accounts.byId.size).toBe(0);
    });
  });
});
