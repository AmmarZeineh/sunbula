import { LocalDate } from '../../../shared/domain/local-date';
import {
  ABSENCE_THRESHOLD,
  absenceWindow,
  isFrequentlyAbsent,
  isWithoutRecitation,
  missedSessionDates,
} from './attention-rules';

const TODAY = LocalDate.parse('2026-11-20'); // a Friday
const at = (iso: string) => new Date(iso);

describe('attention rules', () => {
  describe('isWithoutRecitation', () => {
    it('student enrolled 5 days ago with no recitation is not flagged', () => {
      expect(
        isWithoutRecitation(
          { lastRecitationAt: null, enrollmentStartedAt: at('2026-11-15T08:00:00Z') },
          TODAY,
        ),
      ).toBe(false);
    });
    it('student whose last recitation was 15 days ago is flagged', () => {
      expect(
        isWithoutRecitation(
          {
            lastRecitationAt: at('2026-11-05T08:00:00Z'),
            enrollmentStartedAt: at('2026-01-01T08:00:00Z'),
          },
          TODAY,
        ),
      ).toBe(true);
    });
    it('flags at exactly 14 local days, not at 13', () => {
      const enrolled = at('2026-01-01T08:00:00Z');
      // 2026-11-06 local: 14 days before today.
      expect(
        isWithoutRecitation(
          { lastRecitationAt: at('2026-11-06T08:00:00Z'), enrollmentStartedAt: enrolled },
          TODAY,
        ),
      ).toBe(true);
      expect(
        isWithoutRecitation(
          { lastRecitationAt: at('2026-11-07T08:00:00Z'), enrollmentStartedAt: enrolled },
          TODAY,
        ),
      ).toBe(false);
    });
    it('measures from the later of the last recitation and the enrollment start', () => {
      expect(
        isWithoutRecitation(
          {
            lastRecitationAt: at('2026-09-01T08:00:00Z'),
            enrollmentStartedAt: at('2026-11-15T08:00:00Z'),
          },
          TODAY,
        ),
      ).toBe(false);
    });
    it('uses the Damascus date of the instant', () => {
      // 2026-11-06T21:30Z is 2026-11-07 00:30 in Damascus: 13 days ago.
      expect(
        isWithoutRecitation(
          { lastRecitationAt: at('2026-11-06T21:30:00Z'), enrollmentStartedAt: null },
          TODAY,
        ),
      ).toBe(false);
    });
    it('flags a student with neither a recitation nor an enrollment start', () => {
      expect(
        isWithoutRecitation({ lastRecitationAt: null, enrollmentStartedAt: null }, TODAY),
      ).toBe(true);
    });
  });

  describe('frequent absences', () => {
    it('3 absences in 30 days flagged, 2 not', () => {
      expect(ABSENCE_THRESHOLD).toBe(3);
      expect(isFrequentlyAbsent(3)).toBe(true);
      expect(isFrequentlyAbsent(2)).toBe(false);
    });
    it('the window is the last 30 local days including today', () => {
      const window = absenceWindow(TODAY);
      expect(window.from.iso).toBe('2026-10-22');
      expect(window.to.iso).toBe('2026-11-20');
    });
  });

  describe('missedSessionDates', () => {
    const createdLongAgo = at('2026-01-01T08:00:00Z');
    it('circle scheduled yesterday with no session is flagged; today is not', () => {
      // Thursday = 4 (yesterday), Friday = 5 (today; last Friday is still in the window).
      const missed = missedSessionDates(
        { scheduleDays: [4, 5], createdAt: createdLongAgo },
        new Set(),
        TODAY,
      );
      expect(missed.map((d) => d.iso)).toEqual(['2026-11-19', '2026-11-13']);
    });
    it('a scheduled day with a session is not flagged', () => {
      expect(
        missedSessionDates(
          { scheduleDays: [4], createdAt: createdLongAgo },
          new Set(['2026-11-19']),
          TODAY,
        ),
      ).toEqual([]);
    });
    it('looks back 7 days, newest first', () => {
      const missed = missedSessionDates(
        { scheduleDays: [0, 1, 2, 3, 4, 5, 6], createdAt: createdLongAgo },
        new Set(),
        TODAY,
      );
      expect(missed.map((d) => d.iso)).toEqual([
        '2026-11-19',
        '2026-11-18',
        '2026-11-17',
        '2026-11-16',
        '2026-11-15',
        '2026-11-14',
        '2026-11-13',
      ]);
    });
    it('ignores dates on or before the local day the circle was created', () => {
      // Created 2026-11-17 00:30 Damascus (2026-11-16T21:30Z).
      const missed = missedSessionDates(
        { scheduleDays: [0, 1, 2, 3, 4, 5, 6], createdAt: at('2026-11-16T21:30:00Z') },
        new Set(),
        TODAY,
      );
      expect(missed.map((d) => d.iso)).toEqual(['2026-11-19', '2026-11-18']);
    });
  });
});
