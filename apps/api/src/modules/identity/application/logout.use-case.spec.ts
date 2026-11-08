import { FixedClock } from '../../../../test/support/fixed-clock';
import { FakeAccessTokens, InMemoryRefreshTokens } from '../../../../test/support/identity-fakes';
import { LogoutUseCase } from './logout.use-case';
import { TokenIssuer } from './token-issuer';

describe('LogoutUseCase', () => {
  it('revokes the family of the token and leaves other sessions alone', async () => {
    const repo = new InMemoryRefreshTokens();
    const clock = new FixedClock(new Date('2026-11-04T10:00:00Z'));
    const tokens = new TokenIssuer(new FakeAccessTokens(), repo, clock);
    const session = await tokens.issue('acc');
    await tokens.issue('acc');

    await new LogoutUseCase(repo, clock).execute(session.refreshToken);
    expect(repo.rows.map((r) => r.revokedAt)).toEqual([clock.now(), null]);
  });

  it('ignores unknown tokens', async () => {
    const repo = new InMemoryRefreshTokens();
    const clock = new FixedClock(new Date('2026-11-04T10:00:00Z'));
    await expect(new LogoutUseCase(repo, clock).execute('unknown')).resolves.toBeUndefined();
  });
});
