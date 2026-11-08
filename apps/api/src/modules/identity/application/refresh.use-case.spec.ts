jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { FixedClock } from '../../../../test/support/fixed-clock';
import { FakeAccessTokens, InMemoryRefreshTokens } from '../../../../test/support/identity-fakes';
import { RefreshUseCase } from './refresh.use-case';
import { TokenIssuer } from './token-issuer';

const DAY = 24 * 60 * 60 * 1000;

function setup() {
  const repo = new InMemoryRefreshTokens();
  const clock = new FixedClock(new Date('2026-11-04T10:00:00Z'));
  const tokens = new TokenIssuer(new FakeAccessTokens(), repo, clock);
  return { repo, clock, tokens, useCase: new RefreshUseCase(repo, clock, tokens) };
}

describe('RefreshUseCase', () => {
  it('rotates within the same family with a fresh 90-day expiry', async () => {
    const { tokens, useCase, repo, clock } = setup();
    const first = await tokens.issue('acc');
    clock.set(new Date(clock.now().getTime() + 10 * DAY));
    const second = await useCase.execute(first.refreshToken);

    expect(second.accessToken).toBe('access:acc');
    const [old, fresh] = repo.rows;
    expect(old?.rotatedAt).toEqual(clock.now());
    expect(fresh?.family).toBe(old?.family);
    expect(fresh?.expiresAt).toEqual(new Date(clock.now().getTime() + 90 * DAY));
  });

  it('reuse of a rotated token → REFRESH_REUSED and the whole family is revoked', async () => {
    const { tokens, useCase, repo } = setup();
    const first = await tokens.issue('acc');
    await useCase.execute(first.refreshToken);
    await expect(useCase.execute(first.refreshToken)).rejects.toMatchObject({
      code: 'REFRESH_REUSED',
      kind: 'unauthorized',
    });
    expect(repo.rows.every((r) => r.revokedAt)).toBe(true);
  });

  it('losing a concurrent rotation race counts as reuse', async () => {
    const { tokens, useCase, repo } = setup();
    const first = await tokens.issue('acc');
    repo.loseNextRotationRace = true;
    await expect(useCase.execute(first.refreshToken)).rejects.toMatchObject({
      code: 'REFRESH_REUSED',
    });
    expect(repo.rows.every((r) => r.revokedAt)).toBe(true);
  });

  it('unknown, revoked and expired tokens → INVALID_REFRESH_TOKEN', async () => {
    const { tokens, useCase, repo, clock } = setup();
    await expect(useCase.execute('unknown')).rejects.toMatchObject({
      code: 'INVALID_REFRESH_TOKEN',
    });

    const revoked = await tokens.issue('acc');
    await repo.revokeAllForAccount('acc', clock.now());
    await expect(useCase.execute(revoked.refreshToken)).rejects.toMatchObject({
      code: 'INVALID_REFRESH_TOKEN',
    });

    const expiring = await tokens.issue('other');
    clock.set(new Date(clock.now().getTime() + 90 * DAY));
    await expect(useCase.execute(expiring.refreshToken)).rejects.toMatchObject({
      code: 'INVALID_REFRESH_TOKEN',
    });
  });
});
