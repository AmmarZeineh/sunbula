import { LocalDate } from '../../../shared/domain/local-date';
import { enrollmentCovers } from './circle-enrollment';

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
