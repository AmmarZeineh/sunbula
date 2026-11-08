import { FixedClock } from '../../../../test/support/fixed-clock';
import { FakeAccessTokens, InMemoryRefreshTokens } from '../../../../test/support/identity-fakes';
import { hashRefreshToken, TokenIssuer } from './token-issuer';

describe('TokenIssuer', () => {
  it('issues a 32-byte base64url refresh token stored only as its sha256 hash', async () => {
    const repo = new InMemoryRefreshTokens();
    const clock = new FixedClock(new Date('2026-11-04T10:00:00Z'));
    const pair = await new TokenIssuer(new FakeAccessTokens(), repo, clock).issue('acc');

    expect(pair.refreshToken).toMatch(/^[A-Za-z0-9_-]{43}$/);
    expect(Buffer.from(pair.refreshToken, 'base64url')).toHaveLength(32);
    expect(repo.rows[0]?.tokenHash).toBe(hashRefreshToken(pair.refreshToken));
    expect(repo.rows[0]?.tokenHash).toMatch(/^[0-9a-f]{64}$/);
    expect(repo.rows[0]?.expiresAt).toEqual(new Date('2027-02-02T10:00:00Z'));
  });
});
