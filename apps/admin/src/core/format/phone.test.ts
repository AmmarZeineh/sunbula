import { formatPhone, normalizePhone, phoneMatches } from './phone';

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

describe('formatPhone', () => {
  it('a Syrian number reads as the local number in Arabic digits', () => {
    expect(formatPhone('+963944123456')).toBe('٠٩٤٤ ١٢٣ ٤٥٦');
  });

  it('another country keeps its international form', () => {
    expect(formatPhone('+4915112345678')).toBe('+٤٩١٥١١٢٣٤٥٦٧٨');
  });
});

describe('phoneMatches', () => {
  it('matches a typed part of the local or international number, any digits', () => {
    expect(phoneMatches('+963944123456', '٠٩٤٤ ١٢٣')).toBe(true);
    expect(phoneMatches('+963944123456', '963944')).toBe(true);
    expect(phoneMatches('+963944123456', '0955')).toBe(false);
    expect(phoneMatches('+963944123456', 'مسجد')).toBe(false);
  });
});
