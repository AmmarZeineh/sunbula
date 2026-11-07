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

describe('AccountByPhoneResolver', () => {
  it('invites a passwordless account when no policy is given (platform admin path)', async () => {
    const { resolver } = setup();
    const resolved = await resolver.resolve(phone, 'admin');
    expect(resolved.invite?.code).toEqual(expect.any(String));
    expect(resolved).not.toHaveProperty('inviteWithheld');
  });

  it('invites when the policy allows it, asking with the account id', async () => {
    const { resolver } = setup();
    const mayIssueInvite = jest.fn(async () => true);
    const resolved = await resolver.resolve(phone, 'teacher', { mayIssueInvite });
    expect(mayIssueInvite).toHaveBeenCalledWith(resolved.accountId);
    expect(resolved.invite).toBeDefined();
  });

  it('withholds the code and keeps the open invite when the policy refuses', async () => {
    const { resolver, accounts, issue, invites } = setup();
    const account = accounts.add(phone);
    await issue.issue(account.id, 'admin');
    const before = await invites.findActiveByAccount(account.id);
    const resolved = await resolver.resolve(phone, 'teacher', {
      mayIssueInvite: async () => false,
    });
    expect(resolved).toEqual({ accountId: account.id, inviteWithheld: true });
    expect((await invites.findActiveByAccount(account.id))?.id).toBe(before?.id);
  });

  it('locks the account row before deciding', async () => {
    const { resolver, accounts } = setup();
    const resolved = await resolver.resolve(phone, 'teacher', {
      mayIssueInvite: async () => false,
    });
    expect(accounts.lockedIds).toEqual([resolved.accountId]);
  });

  it('never asks for an account with a password', async () => {
    const { resolver, accounts } = setup();
    accounts.add(phone, 'hashed:pw');
    const mayIssueInvite = jest.fn(async () => false);
    expect(await resolver.resolve(phone, 'teacher', { mayIssueInvite })).not.toHaveProperty(
      'inviteWithheld',
    );
    expect(mayIssueInvite).not.toHaveBeenCalled();
  });
});
