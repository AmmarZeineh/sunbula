jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { FixedClock } from '../../../../test/support/fixed-clock';
import { InMemoryAccounts, InMemoryInvites } from '../../../../test/support/identity-fakes';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { InviteCode } from '../domain/invite-code';
import { inviteMessage, IssueInviteService } from './issue-invite.service';

const settings = { invitePepper: 'pepper' };

function setup() {
  const accounts = new InMemoryAccounts();
  const invites = new InMemoryInvites();
  const clock = new FixedClock(new Date('2026-11-04T10:00:00Z'));
  const service = new IssueInviteService(accounts, invites, settings, clock);
  const target = accounts.add(PhoneNumber.parse('0944 123 456'));
  return { accounts, invites, clock, service, target };
}

describe('inviteMessage', () => {
  it('admin invites point to the dashboard', () => {
    expect(inviteMessage('ABC', 'ADMIN')).toBe(
      'السلام عليكم، تمت دعوتك إلى تطبيق سنبلة لمتابعة حلقات تحفيظ القرآن الكريم.\n' +
        'رمز الدعوة: ABC\n' +
        'افتح لوحة إدارة سنبلة وأدخل رقم هاتفك ورمز الدعوة.',
    );
  });
});

describe('IssueInviteService', () => {
  it('builds the exact Arabic message and a wa.me link to the target number', async () => {
    const { service, target, invites } = setup();
    const issued = await service.issue(target.id, 'issuer-id');

    expect(issued.message).toBe(
      'السلام عليكم، تمت دعوتك إلى تطبيق سنبلة لمتابعة حلقات تحفيظ القرآن الكريم.\n' +
        `رمز الدعوة: ${issued.code}\n` +
        'افتح تطبيق سنبلة وأدخل رقم هاتفك ورمز الدعوة.',
    );
    expect(issued.whatsappUrl).toBe(
      `https://wa.me/963944123456?text=${encodeURIComponent(issued.message)}`,
    );
    expect(issued.expiresAt).toEqual(new Date('2026-11-11T10:00:00Z'));
    const stored = await invites.findActiveByAccount(target.id);
    expect(stored?.codeHash).toBe(InviteCode.hash(issued.code, 'pepper'));
    expect(stored?.issuedBy).toBe('issuer-id');
  });

  it('revokes the previous open invite of the account', async () => {
    const { service, target, invites } = setup();
    const first = await service.issue(target.id, 'issuer-id');
    const second = await service.issue(target.id, 'issuer-id');
    const old = await invites.findByCodeHash(InviteCode.hash(first.code, 'pepper'));
    expect(old?.revokedAt).not.toBeNull();
    expect((await invites.findActiveByAccount(target.id))?.codeHash).toBe(
      InviteCode.hash(second.code, 'pepper'),
    );
  });

  it('unknown account → ACCOUNT_NOT_FOUND', async () => {
    const { service } = setup();
    await expect(service.issue('missing', 'issuer-id')).rejects.toMatchObject({
      code: 'ACCOUNT_NOT_FOUND',
      kind: 'not_found',
    });
  });
});
