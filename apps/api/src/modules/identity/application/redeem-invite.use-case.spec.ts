jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { FixedClock } from '../../../../test/support/fixed-clock';
import {
  FakeAccessTokens,
  FakeHasher,
  InMemoryAccounts,
  InMemoryInvites,
  InMemoryRefreshTokens,
} from '../../../../test/support/identity-fakes';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { Invite } from '../domain/invite';
import { RedeemInviteUseCase } from './redeem-invite.use-case';
import { TokenIssuer } from './token-issuer';

const PEPPER = 'pepper';

function setup() {
  const accounts = new InMemoryAccounts();
  const invites = new InMemoryInvites();
  const refreshTokens = new InMemoryRefreshTokens();
  const clock = new FixedClock(new Date('2026-11-04T10:00:00Z'));
  const tokens = new TokenIssuer(new FakeAccessTokens(), refreshTokens, clock);
  const useCase = new RedeemInviteUseCase(
    accounts,
    invites,
    refreshTokens,
    new FakeHasher(),
    { invitePepper: PEPPER, appDownloadUrl: 'https://x.example' },
    clock,
    tokens,
  );
  const account = accounts.add(PhoneNumber.parse('+963944123456'));
  const { invite, plainCode } = Invite.issue(account.id, account.id, clock, PEPPER);
  void invites.save(invite);
  return { accounts, invites, refreshTokens, clock, useCase, account, invite, plainCode };
}

describe('RedeemInviteUseCase', () => {
  it('sets the password, marks the invite used, revokes old refresh tokens and issues tokens', async () => {
    const { useCase, account, invite, plainCode, refreshTokens, clock } = setup();
    await refreshTokens.create({
      id: 'old',
      accountId: account.id,
      family: 'f',
      tokenHash: 'h',
      expiresAt: new Date('2027-01-01T00:00:00Z'),
      rotatedAt: null,
      revokedAt: null,
    });

    const result = await useCase.execute({
      phone: '0944 123 456',
      code: plainCode.toLowerCase(),
      password: 'sunbula-pass',
    });

    expect(result.accessToken).toBe(`access:${account.id}`);
    expect(account.passwordHash).toBe('hashed:sunbula-pass');
    expect(invite.usedAt).toEqual(clock.now());
    expect(refreshTokens.rows.find((r) => r.id === 'old')?.revokedAt).toEqual(clock.now());
    expect(refreshTokens.rows.filter((r) => !r.revokedAt)).toHaveLength(1);
  });

  it('wrong code → INVALID_INVITE and counts a failed attempt', async () => {
    const { useCase, invite, account } = setup();
    await expect(
      useCase.execute({ phone: '+963944123456', code: 'WRONG234', password: 'sunbula-pass' }),
    ).rejects.toMatchObject({ code: 'INVALID_INVITE', kind: 'unauthorized' });
    expect(invite.failedAttempts).toBe(1);
    expect(account.passwordHash).toBeNull();
  });

  it("another account's valid code counts as a failure on this account's invite", async () => {
    const { useCase, invite, accounts, invites, clock } = setup();
    const other = accounts.add(PhoneNumber.parse('+963944000111'));
    const issued = Invite.issue(other.id, other.id, clock, PEPPER);
    await invites.save(issued.invite);

    await expect(
      useCase.execute({ phone: '+963944123456', code: issued.plainCode, password: 'sunbula-pass' }),
    ).rejects.toMatchObject({ code: 'INVALID_INVITE' });
    expect(invite.failedAttempts).toBe(1);
    expect(issued.invite.usedAt).toBeNull();
  });

  it('wrong code never reveals the open invite state (expired → still INVALID_INVITE)', async () => {
    const { useCase, clock, invite } = setup();
    clock.set(new Date('2026-12-01T00:00:00Z'));
    await expect(
      useCase.execute({ phone: '+963944123456', code: 'WRONG234', password: 'sunbula-pass' }),
    ).rejects.toMatchObject({ code: 'INVALID_INVITE' });
    expect(invite.failedAttempts).toBe(1);
  });

  it('unknown phone → INVALID_INVITE', async () => {
    const { useCase, plainCode } = setup();
    await expect(
      useCase.execute({ phone: '+963944999999', code: plainCode, password: 'sunbula-pass' }),
    ).rejects.toMatchObject({ code: 'INVALID_INVITE' });
  });

  it('reports the state of the presented code (INVITE_USED)', async () => {
    const { useCase, plainCode } = setup();
    await useCase.execute({ phone: '+963944123456', code: plainCode, password: 'sunbula-pass' });
    await expect(
      useCase.execute({ phone: '+963944123456', code: plainCode, password: 'sunbula-pass' }),
    ).rejects.toMatchObject({ code: 'INVITE_USED', kind: 'conflict' });
  });

  it('short password → PASSWORD_TOO_SHORT before any attempt is counted', async () => {
    const { useCase, invite } = setup();
    await expect(
      useCase.execute({ phone: '+963944123456', code: 'WRONG234', password: 'short' }),
    ).rejects.toMatchObject({ code: 'PASSWORD_TOO_SHORT' });
    expect(invite.failedAttempts).toBe(0);
  });
});
