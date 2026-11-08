import { retryDelayMs } from './retry-backoff';

describe('retryDelayMs', () => {
  it('starts at 10 s and doubles with each failure', () => {
    expect([1, 2, 3, 4, 9].map(retryDelayMs)).toEqual([10_000, 20_000, 40_000, 80_000, 2_560_000]);
  });

  it('is capped at 1 hour', () => {
    expect(retryDelayMs(10)).toBe(3_600_000);
    expect(retryDelayMs(40)).toBe(3_600_000);
  });
});
