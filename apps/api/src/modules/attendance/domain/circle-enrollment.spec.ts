import { LocalDate } from '../../../shared/domain/local-date';
import { enrollmentCovers, enrollmentCoversAt } from './circle-enrollment';

const base = { studentId: 's', studentStatus: 'ACTIVE' as const, studentCurrentMosqueId: 'm' };

describe('enrollmentCovers', () => {
  // 2026-11-03T21:30Z is 00:30 on 2026-11-04 in Damascus.
  const started = new Date('2026-11-03T21:30:00Z');

  it('covers from the local start date on, while open', () => {
    const open = { ...base, startedAt: started, endedAt: null };
    expect(enrollmentCovers(open, LocalDate.parse('2026-11-03'))).toBe(false);
    expect(enrollmentCovers(open, LocalDate.parse('2026-11-04'))).toBe(true);
    expect(enrollmentCovers(open, LocalDate.parse('2027-01-01'))).toBe(true);
  });

  it('covers up to and including the local end date', () => {
    // 2026-11-10T20:30Z is 23:30 on 2026-11-10 in Damascus.
    const ended = { ...base, startedAt: started, endedAt: new Date('2026-11-10T20:30:00Z') };
    expect(enrollmentCovers(ended, LocalDate.parse('2026-11-10'))).toBe(true);
    expect(enrollmentCovers(ended, LocalDate.parse('2026-11-11'))).toBe(false);
  });
});

describe('enrollmentCoversAt', () => {
  const startedAt = new Date('2026-11-01T09:00:00Z');
  const endedAt = new Date('2026-11-05T09:00:00Z');

  it('covers from the start instant, up to but not including the end', () => {
    const ended = { ...base, startedAt, endedAt };
    expect(enrollmentCoversAt(ended, new Date(startedAt.getTime() - 1))).toBe(false);
    expect(enrollmentCoversAt(ended, startedAt)).toBe(true);
    expect(enrollmentCoversAt(ended, new Date(endedAt.getTime() - 1))).toBe(true);
    expect(enrollmentCoversAt(ended, endedAt)).toBe(false);
    expect(enrollmentCoversAt({ ...ended, endedAt: null }, new Date('2030-01-01'))).toBe(true);
  });
});
