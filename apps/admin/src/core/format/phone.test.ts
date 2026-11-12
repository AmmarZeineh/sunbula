import { normalizePhone } from './phone';

describe('normalizePhone', () => {
  it('turns Arabic digits to ASCII and drops spaces and dashes', () => {
    expect(normalizePhone('٠٩٤٤ ٥٥٥-٧٧٧')).toBe('0944555777');
  });

  it('keeps the leading plus', () => {
    expect(normalizePhone('+963 944 555 777')).toBe('+963944555777');
  });

  it('turns Persian digits too', () => {
    expect(normalizePhone('۰۹۴۴۵۵۵۷۷۷')).toBe('0944555777');
  });
});
