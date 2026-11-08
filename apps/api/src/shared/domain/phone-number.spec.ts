import { PhoneNumber } from './phone-number';

describe('PhoneNumber', () => {
  it.each(['0944123456', '+963 944 123 456', '00963944123456', '944123456', '0944-123-456'])(
    'normalizes %s',
    (raw) => expect(PhoneNumber.parse(raw).e164).toBe('+963944123456'),
  );
  it('keeps foreign numbers', () =>
    expect(PhoneNumber.parse('+905321234567').e164).toBe('+905321234567'));
  it.each(['', '12', 'abc', '+963 12'])('rejects %s', (raw) =>
    expect(() => PhoneNumber.parse(raw)).toThrow(
      expect.objectContaining({ code: 'INVALID_PHONE' }),
    ),
  );
  it('whatsapp digits', () =>
    expect(PhoneNumber.parse('0944123456').toWhatsAppDigits()).toBe('963944123456'));
});
