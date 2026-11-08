import { FixedClock } from '../../../../test/support/fixed-clock';
import { AttendanceRecord } from './attendance-record';

const clock = new FixedClock(new Date('2026-11-04T10:00:00Z'));

function recorded(status: 'PRESENT' | 'ABSENT' = 'PRESENT') {
  return AttendanceRecord.record(
    { sessionId: 's', studentId: 'st', mosqueId: 'm', status, recordedBy: 't' },
    clock,
  );
}

describe('AttendanceRecord', () => {
  it('is recorded with who and when, updatedAt = recordedAt', () => {
    expect(recorded('ABSENT').toProps()).toEqual({
      id: expect.any(String),
      sessionId: 's',
      studentId: 'st',
      mosqueId: 'm',
      status: 'ABSENT',
      recordedBy: 't',
      recordedAt: clock.now(),
      updatedAt: clock.now(),
    });
    expect(recorded('ABSENT').isAbsent).toBe(true);
    expect(recorded('PRESENT').isAbsent).toBe(false);
  });

  it('a correction changes status and updatedAt, keeping recordedBy/recordedAt', () => {
    const record = recorded('PRESENT');
    const later = new FixedClock(new Date('2026-11-04T12:00:00Z'));
    record.correct('LATE', later);
    expect(record.toProps()).toMatchObject({
      status: 'LATE',
      recordedBy: 't',
      recordedAt: clock.now(),
      updatedAt: later.now(),
    });
  });

  it('exposes what EditWindow checks', () => {
    expect(recorded().editable).toEqual({
      recordedBy: 't',
      recordedAt: clock.now(),
      mosqueId: 'm',
    });
  });
});
