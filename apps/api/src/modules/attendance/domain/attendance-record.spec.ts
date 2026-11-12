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
      arrivedAt: clock.now(),
      clientRecordId: null,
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

  it('an offline write keeps the client time and id; updatedAt is its arrival', () => {
    const inClass = new Date('2026-11-01T07:00:00Z');
    const record = AttendanceRecord.record(
      {
        sessionId: 's',
        studentId: 'st',
        mosqueId: 'm',
        status: 'PRESENT',
        recordedBy: 't',
        recordedAt: inClass,
        clientRecordId: 'client-1',
      },
      clock,
    );
    expect(record.toProps()).toMatchObject({
      recordedAt: inClass,
      updatedAt: clock.now(),
      arrivedAt: clock.now(),
      clientRecordId: 'client-1',
    });
  });

  it('an offline correction changes status and client id, reporting both before and after', () => {
    const record = recorded('PRESENT');
    const later = new FixedClock(new Date('2026-11-04T12:00:00Z'));
    expect(record.correctOffline('LATE', 'client-2', later)).toEqual({
      before: { status: 'PRESENT', clientRecordId: null },
      after: { status: 'LATE', clientRecordId: 'client-2' },
    });
    expect(record.toProps()).toMatchObject({
      status: 'LATE',
      recordedBy: 't',
      recordedAt: clock.now(),
      updatedAt: later.now(),
      arrivedAt: clock.now(),
      clientRecordId: 'client-2',
    });
  });

  it("the teacher's offline record takes over status, recorder, time and client id", () => {
    const record = recorded('PRESENT');
    const later = new FixedClock(new Date('2026-11-06T12:00:00Z'));
    const inClass = new Date('2026-11-04T09:00:00Z');
    const change = record.replaceBy(
      { status: 'ABSENT', recordedBy: 'teacher', recordedAt: inClass, clientRecordId: 'client-3' },
      later,
    );
    expect(change).toEqual({
      before: {
        status: 'PRESENT',
        recordedBy: 't',
        recordedAt: clock.now().toISOString(),
        clientRecordId: null,
      },
      after: {
        status: 'ABSENT',
        recordedBy: 'teacher',
        recordedAt: inClass.toISOString(),
        clientRecordId: 'client-3',
      },
    });
    expect(record.editable).toEqual({ recordedBy: 'teacher', recordedAt: inClass, mosqueId: 'm' });
    expect(record.updatedAt).toEqual(later.now());
    expect(record.arrivedAt).toEqual(later.now());
  });

  it('exposes what EditWindow checks', () => {
    expect(recorded().editable).toEqual({
      recordedBy: 't',
      recordedAt: clock.now(),
      mosqueId: 'm',
    });
  });
});
