import { InviteCode } from './invite-code';

describe('InviteCode', () => {
  it('code uses only unambiguous characters and is 8 long', () => {
    for (let i = 0; i < 50; i++) {
      expect(InviteCode.generate('pepper').plain).toMatch(/^[2-9A-HJKMNP-Z]{8}$/);
    }
  });

  it('returns the hash matching hash(plain, pepper)', () => {
    const { plain, hash } = InviteCode.generate('pepper');
    expect(InviteCode.hash(plain, 'pepper')).toBe(hash);
    expect(InviteCode.hash(plain, 'other')).not.toBe(hash);
  });

  it('normalizes "ab2c-d3ef " to the same hash as "AB2CD3EF"', () => {
    expect(InviteCode.hash('ab2c-d3ef ', 'p')).toBe(InviteCode.hash('AB2CD3EF', 'p'));
  });
});
