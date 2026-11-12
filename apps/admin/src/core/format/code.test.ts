import { groupCode } from './code';

describe('groupCode', () => {
  it('splits an even code in two halves', () => {
    expect(groupCode('K7M42QRT')).toBe('K7M4-2QRT');
    expect(groupCode('K7M42Q')).toBe('K7M-42Q');
  });

  it('leaves a short or odd code as is', () => {
    expect(groupCode('K7M42')).toBe('K7M42');
    expect(groupCode('K7M4')).toBe('K7M4');
  });
});
