import { LocalDate } from '../../../shared/domain/local-date';
import { LocalMonth } from './local-month';

describe('LocalMonth', () => {
  it('spans the Damascus days of the month as dates and instants', () => {
    const month = LocalMonth.parse('2026-11');
    expect(month.iso).toBe('2026-11');
    expect(month.firstDay.iso).toBe('2026-11-01');
    expect(month.nextFirstDay.iso).toBe('2026-12-01');
    expect(month.startInstant.toISOString()).toBe('2026-10-31T21:00:00.000Z');
    expect(month.endInstant.toISOString()).toBe('2026-11-30T21:00:00.000Z');
  });
  it('rolls over the year', () => {
    expect(LocalMonth.parse('2026-12').nextFirstDay.iso).toBe('2027-01-01');
  });
  it('is the month of a local date', () => {
    expect(LocalMonth.of(LocalDate.parse('2026-02-28')).iso).toBe('2026-02');
  });
  it('rejects a malformed month', () => {
    expect(() => LocalMonth.parse('2026-13')).toThrow(
      expect.objectContaining({ code: 'INVALID_DATE' }),
    );
  });
});
