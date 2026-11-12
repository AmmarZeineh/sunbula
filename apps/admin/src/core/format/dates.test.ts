import { formatDate } from './dates';

describe('formatDate', () => {
  it('is the Arabic date in Damascus', () => {
    expect(formatDate('2026-11-19T22:30:00.000Z')).toBe('٢٠ تشرين الثاني ٢٠٢٦');
  });
});
