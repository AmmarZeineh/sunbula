import { arabicNumber, countMosques, validDays } from './count';

describe('Arabic counts', () => {
  it('numbers use Arabic digits', () => {
    expect(arabicNumber(12)).toBe('١٢');
  });

  it('mosques follow Arabic plural forms', () => {
    expect(countMosques(0)).toBe('لا مساجد');
    expect(countMosques(1)).toBe('مسجد واحد');
    expect(countMosques(2)).toBe('مسجدان');
    expect(countMosques(3)).toBe('٣ مساجد');
    expect(countMosques(11)).toBe('١١ مسجدًا');
    expect(countMosques(100)).toBe('١٠٠ مسجد');
  });

  it("an invite's validity uses the app's wording", () => {
    expect(validDays(1)).toBe('صالح ليوم واحد');
    expect(validDays(2)).toBe('صالح ليومين');
    expect(validDays(7)).toBe('صالح لمدة ٧ أيام');
    expect(validDays(14)).toBe('صالح لمدة ١٤ يومًا');
  });
});
