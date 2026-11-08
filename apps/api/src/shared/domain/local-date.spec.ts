import { FixedClock } from '../../../test/support/fixed-clock';
import { LocalDate } from './local-date';

describe('LocalDate', () => {
  it('Damascus late evening is still the same local day', () => {
    const clock = new FixedClock(new Date('2026-11-04T20:30:00Z')); // 23:30 Damascus (UTC+3)
    expect(LocalDate.today(clock).iso).toBe('2026-11-04');
  });
  it('Damascus just after midnight is the next day', () => {
    const clock = new FixedClock(new Date('2026-11-04T21:30:00Z')); // 00:30 Damascus
    expect(LocalDate.today(clock).iso).toBe('2026-11-05');
  });
  it('follows clock changes', () => {
    const clock = new FixedClock(new Date('2026-11-04T10:00:00Z'));
    clock.set(new Date('2026-12-31T22:00:00Z'));
    expect(LocalDate.today(clock).iso).toBe('2027-01-01');
  });
  it('ofInstant gives the Damascus calendar date of an instant', () => {
    expect(LocalDate.ofInstant(new Date('2026-11-04T20:59:59.999Z')).iso).toBe('2026-11-04');
    expect(LocalDate.ofInstant(new Date('2026-11-04T21:00:00Z')).iso).toBe('2026-11-05');
  });
  it('parses and rejects invalid ISO dates', () => {
    expect(LocalDate.parse('2026-02-28').iso).toBe('2026-02-28');
    expect(() => LocalDate.parse('2026-02-30')).toThrow(
      expect.objectContaining({ code: 'INVALID_DATE' }),
    );
    expect(() => LocalDate.parse('nope')).toThrow(
      expect.objectContaining({ code: 'INVALID_DATE' }),
    );
  });
  it('weekday has 0 = Sunday', () => {
    expect(LocalDate.parse('2026-11-01').weekday()).toBe(0);
    expect(LocalDate.parse('2026-11-04').weekday()).toBe(3);
    expect(LocalDate.parse('2026-11-07').weekday()).toBe(6);
  });
  it('addDays crosses month and year boundaries', () => {
    expect(LocalDate.parse('2026-11-30').addDays(1).iso).toBe('2026-12-01');
    expect(LocalDate.parse('2026-12-31').addDays(1).iso).toBe('2027-01-01');
    expect(LocalDate.parse('2026-03-01').addDays(-1).iso).toBe('2026-02-28');
  });
  it('startOfMonth, isAfter, isBefore', () => {
    const d = LocalDate.parse('2026-11-17');
    expect(d.startOfMonth().iso).toBe('2026-11-01');
    expect(d.isAfter(LocalDate.parse('2026-11-16'))).toBe(true);
    expect(d.isBefore(LocalDate.parse('2026-11-18'))).toBe(true);
    expect(d.isAfter(d)).toBe(false);
    expect(d.isBefore(d)).toBe(false);
  });
  it('startInstant is local midnight in Damascus as a UTC instant', () => {
    expect(LocalDate.parse('2026-11-01').startInstant().toISOString()).toBe(
      '2026-10-31T21:00:00.000Z',
    );
    expect(LocalDate.parse('2027-01-01').startInstant().toISOString()).toBe(
      '2026-12-31T21:00:00.000Z',
    );
    expect(LocalDate.ofInstant(LocalDate.parse('2026-06-15').startInstant()).iso).toBe(
      '2026-06-15',
    );
  });
});
