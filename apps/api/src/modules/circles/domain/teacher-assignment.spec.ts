import { FixedClock } from '../../../../test/support/fixed-clock';
import { TeacherAssignment } from './teacher-assignment';

const START = new Date('2026-09-01T09:00:00Z');
const END = new Date('2026-10-01T09:00:00Z');

describe('TeacherAssignment', () => {
  it('starts open at the clock time and covers every instant from then on', () => {
    const assignment = TeacherAssignment.start(
      { circleId: 'circle-1', accountId: 'teacher-1' },
      new FixedClock(START),
    );
    expect(assignment.toProps()).toEqual({
      id: expect.any(String),
      circleId: 'circle-1',
      accountId: 'teacher-1',
      startedAt: START,
      endedAt: null,
    });
    expect(assignment.isOpen).toBe(true);
    expect(assignment.covers(new Date(START.getTime() - 1))).toBe(false);
    expect(assignment.covers(START)).toBe(true);
    expect(assignment.covers(new Date('2030-01-01T00:00:00Z'))).toBe(true);
  });

  it('once ended covers up to, not including, the end; ending again keeps the first end', () => {
    const assignment = TeacherAssignment.start(
      { circleId: 'circle-1', accountId: 'teacher-1' },
      new FixedClock(START),
    );
    assignment.end(new FixedClock(END));
    assignment.end(new FixedClock(new Date('2026-12-01T00:00:00Z')));
    expect(assignment.isOpen).toBe(false);
    expect(assignment.toProps().endedAt).toEqual(END);
    expect(assignment.covers(new Date(END.getTime() - 1))).toBe(true);
    expect(assignment.covers(END)).toBe(false);
  });
});
