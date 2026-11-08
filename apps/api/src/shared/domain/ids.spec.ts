import { newId } from './ids';

describe('newId', () => {
  it('returns a UUIDv7', () => {
    expect(newId()).toMatch(
      /^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/,
    );
  });
  it('is unique', () => expect(newId()).not.toBe(newId()));
});
