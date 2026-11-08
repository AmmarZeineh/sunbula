import { FixedClock } from '../../../test/support/fixed-clock';
import { LocalDate } from './local-date';
import { assertRecordedAt, assertSessionDateNotInFuture } from './record-time';

// 13:00 on Wednesday 2026-11-04 in Damascus (UTC+3).
const clock = new FixedClock(new Date('2026-11-04T10:00:00Z'));

describe('record time', () => {
  it('a session date may be today or any day before it, never after', () => {
    expect(() => assertSessionDateNotInFuture(LocalDate.parse('2026-11-04'), clock)).not.toThrow();
    expect(() => assertSessionDateNotInFuture(LocalDate.parse('2020-01-01'), clock)).not.toThrow();
    expect(() => assertSessionDateNotInFuture(LocalDate.parse('2026-11-05'), clock)).toThrow(
      expect.objectContaining({ code: 'SESSION_DATE_IN_FUTURE', kind: 'validation' }),
    );
  });

  it('recordedAt may be up to 5 minutes ahead of the server clock', () => {
    expect(() => assertRecordedAt(new Date('2026-11-04T10:05:00Z'), clock)).not.toThrow();
    expect(() => assertRecordedAt(new Date('2026-11-04T10:05:00.001Z'), clock)).toThrow(
      expect.objectContaining({ code: 'RECORDED_AT_IN_FUTURE', kind: 'validation' }),
    );
    expect(() => assertRecordedAt(new Date('2025-01-01T00:00:00Z'), clock)).not.toThrow();
  });

  it('recordedAt must fall on the session date in Damascus', () => {
    const date = LocalDate.parse('2026-11-03');
    expect(() => assertRecordedAt(new Date('2026-11-03T20:59:59Z'), clock, date)).not.toThrow();
    expect(() => assertRecordedAt(new Date('2026-11-03T21:00:00Z'), clock, date)).toThrow(
      expect.objectContaining({ code: 'RECORDED_AT_NOT_ON_DATE', kind: 'validation' }),
    );
    expect(() => assertRecordedAt(new Date('2026-11-02T20:59:59Z'), clock, date)).toThrow(
      expect.objectContaining({ code: 'RECORDED_AT_NOT_ON_DATE' }),
    );
  });
});
