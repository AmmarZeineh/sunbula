import { FixedClock } from '../../../../test/support/fixed-clock';
import { LocalDate } from '../../../shared/domain/local-date';
import { Session, assertSessionDateAllowed, isScheduledOn } from './session';

// 23:30 in Damascus on Wednesday 2026-11-04.
const clock = new FixedClock(new Date('2026-11-04T20:30:00Z'));
const circle = { id: 'c', mosqueId: 'm', scheduleDays: [3] };

describe('Session', () => {
  it('is SCHEDULED on one of the circle’s weekdays, EXTRA otherwise', () => {
    const wednesday = Session.open(
      { circle, date: LocalDate.parse('2026-11-04'), openedBy: 't' },
      clock,
    );
    expect(wednesday.toProps()).toEqual({
      id: expect.any(String),
      circleId: 'c',
      mosqueId: 'm',
      date: '2026-11-04',
      kind: 'SCHEDULED',
      openedBy: 't',
      openedAt: clock.now(),
    });
    const tuesday = Session.open(
      { circle, date: LocalDate.parse('2026-11-03'), openedBy: 't' },
      clock,
    );
    expect(tuesday.kind).toBe('EXTRA');
  });

  it('isScheduledOn reads the weekday of the local date (0 = Sunday)', () => {
    expect(isScheduledOn([0, 3], LocalDate.parse('2026-11-01'))).toBe(true);
    expect(isScheduledOn([0, 3], LocalDate.parse('2026-11-04'))).toBe(true);
    expect(isScheduledOn([0, 3], LocalDate.parse('2026-11-05'))).toBe(false);
  });

  it('allows today and the 7 days before it, in Damascus time', () => {
    for (const iso of ['2026-11-04', '2026-10-28']) {
      expect(() => assertSessionDateAllowed(LocalDate.parse(iso), clock)).not.toThrow();
    }
  });

  it.each(['2026-10-27', '2026-11-05'])('refuses %s → 400 SESSION_DATE_OUT_OF_RANGE', (iso) => {
    const error = expect.objectContaining({
      code: 'SESSION_DATE_OUT_OF_RANGE',
      kind: 'validation',
    });
    expect(() => assertSessionDateAllowed(LocalDate.parse(iso), clock)).toThrow(error);
    expect(() =>
      Session.open({ circle, date: LocalDate.parse(iso), openedBy: 't' }, clock),
    ).toThrow(error);
  });

  it('after midnight in Damascus (21:30Z) the window moves to the next day', () => {
    const afterMidnight = new FixedClock(new Date('2026-11-04T21:30:00Z'));
    expect(() =>
      assertSessionDateAllowed(LocalDate.parse('2026-11-05'), afterMidnight),
    ).not.toThrow();
    expect(() => assertSessionDateAllowed(LocalDate.parse('2026-10-28'), afterMidnight)).toThrow(
      expect.objectContaining({ code: 'SESSION_DATE_OUT_OF_RANGE' }),
    );
  });

  it('openForRecords accepts any past date, but not one after today (Damascus)', () => {
    const old = Session.openForRecords(
      { circle, date: LocalDate.parse('2025-03-02'), openedBy: 't' },
      clock,
    );
    expect(old.toProps()).toMatchObject({
      date: '2025-03-02',
      kind: 'EXTRA',
      openedAt: clock.now(),
    });
    expect(() =>
      Session.openForRecords({ circle, date: LocalDate.parse('2026-11-05'), openedBy: 't' }, clock),
    ).toThrow(expect.objectContaining({ code: 'SESSION_DATE_IN_FUTURE' }));
  });
});
