import { phoneTrackerOf } from './phone-throttler.guard';

describe('phoneTrackerOf', () => {
  it.each(['0944 123 456', '+963 944 123 456', '00963944123456', '944123456'])(
    'counts every format of one number as its E.164 form (%s)',
    (phone) => {
      expect(phoneTrackerOf({ phone, password: 'x' })).toBe('+963944123456');
    },
  );

  it('counts an unparseable number as typed, trimmed', () => {
    expect(phoneTrackerOf({ phone: ' 12 ' })).toBe('12');
  });

  it.each([undefined, null, {}, { phone: 944123456 }])(
    'does not count a body without a phone string (%p)',
    (body) => {
      expect(phoneTrackerOf(body)).toBeNull();
    },
  );
});
