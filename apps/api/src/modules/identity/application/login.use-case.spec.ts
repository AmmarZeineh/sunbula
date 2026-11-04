import { FixedClock } from '../../../../test/support/fixed-clock';
import {
  FakeAccessTokens,
  FakeHasher,
  InMemoryAccounts,
  InMemoryRefreshTokens,
} from '../../../../test/support/identity-fakes';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { LoginUseCase } from './login.use-case';
import { TokenIssuer } from './token-issuer';

function setup() {
  const accounts = new InMemoryAccounts();
  const hasher = new FakeHasher();
  const clock = new FixedClock(new Date('2026-11-04T10:00:00Z'));
  const tokens = new TokenIssuer(new FakeAccessTokens(), new InMemoryRefreshTokens(), clock);
  const useCase = new LoginUseCase(accounts, hasher, tokens);
  const account = accounts.add(PhoneNumber.parse('+963944123456'), 'hashed:sunbula-pass');
  return { accounts, hasher, useCase, account };
}

describe('LoginUseCase', () => {
  it('logs in with any phone format', async () => {
    const { useCase, account } = setup();
    const r = await useCase.execute({ phone: '00963944123456', password: 'sunbula-pass' });
    expect(r.accessToken).toBe(`access:${account.id}`);
  });

  it('wrong password → INVALID_CREDENTIALS', async () => {
    const { useCase } = setup();
    await expect(
      useCase.execute({ phone: '+963944123456', password: 'wrong-pass' }),
    ).rejects.toMatchObject({ code: 'INVALID_CREDENTIALS', kind: 'unauthorized' });
  });

  it('unknown phone → INVALID_CREDENTIALS after still verifying a password hash', async () => {
    const { useCase, hasher } = setup();
    await expect(
      useCase.execute({ phone: '+963944999999', password: 'sunbula-pass' }),
    ).rejects.toMatchObject({ code: 'INVALID_CREDENTIALS' });
    expect(hasher.verified).toHaveLength(1);
  });

  it('account without a password → INVALID_CREDENTIALS', async () => {
    const { useCase, accounts, hasher } = setup();
    accounts.add(PhoneNumber.parse('+963944000222'));
    await expect(
      useCase.execute({ phone: '+963944000222', password: 'sunbula-timing-equalizer' }),
    ).rejects.toMatchObject({ code: 'INVALID_CREDENTIALS' });
    expect(hasher.verified).toHaveLength(1);
  });
});
