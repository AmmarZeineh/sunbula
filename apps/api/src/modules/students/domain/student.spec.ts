import { FixedClock } from '../../../../test/support/fixed-clock';
import { Student, type CirclePlacement } from './student';

const clock = new FixedClock(new Date('2026-11-07T10:00:00Z'));
const circle: CirclePlacement = { id: 'circle-a', mosqueId: 'mosque-1', isActive: true };
const sibling: CirclePlacement = { id: 'circle-b', mosqueId: 'mosque-1', isActive: true };

function newStudent(): Student {
  return Student.create({ fullName: '  Omar  ', circle }, clock);
}

describe('Student', () => {
  it('is created ACTIVE in its circle with one open enrollment', () => {
    const student = newStudent();
    expect(student.toProps()).toMatchObject({
      fullName: 'Omar',
      status: 'ACTIVE',
      currentCircleId: 'circle-a',
      currentMosqueId: 'mosque-1',
      createdAt: clock.now(),
    });
    expect(student.openEnrollment?.toProps()).toMatchObject({
      studentId: student.id,
      circleId: 'circle-a',
      mosqueId: 'mosque-1',
      startedAt: clock.now(),
      endedAt: null,
    });
    expect(student.enrollmentChanges().map((e) => e.id)).toEqual([student.openEnrollment?.id]);
  });

  it.each(['', '   ', 'x'.repeat(121)])('rejects the name %j with INVALID_STUDENT_NAME', (name) => {
    expect(() => Student.create({ fullName: name, circle }, clock)).toThrow(
      expect.objectContaining({ code: 'INVALID_STUDENT_NAME', kind: 'validation' }),
    );
  });

  it('accepts a 120-character name', () => {
    expect(Student.create({ fullName: 'x'.repeat(120), circle }, clock).fullName).toHaveLength(120);
  });

  it('cannot be placed in an archived circle', () => {
    expect(() =>
      Student.create({ fullName: 'Omar', circle: { ...circle, isActive: false } }, clock),
    ).toThrow(expect.objectContaining({ code: 'CIRCLE_ARCHIVED' }));
  });

  it('renames with the same rule', () => {
    const student = newStudent();
    student.rename(' Omar Ali ');
    expect(student.fullName).toBe('Omar Ali');
    expect(() => student.rename(' ')).toThrow(
      expect.objectContaining({ code: 'INVALID_STUDENT_NAME' }),
    );
  });

  describe('moveTo', () => {
    it('ends the open enrollment and opens one in the target circle, ended first', () => {
      const student = newStudent();
      const first = student.openEnrollment;
      const later = new FixedClock(new Date('2026-11-20T08:00:00Z'));
      student.moveTo(sibling, later);

      expect(student.currentCircleId).toBe('circle-b');
      expect(student.currentMosqueId).toBe('mosque-1');
      expect(student.openEnrollment?.toProps()).toMatchObject({
        circleId: 'circle-b',
        mosqueId: 'mosque-1',
        startedAt: later.now(),
        endedAt: null,
      });
      const changes = student.enrollmentChanges().map((e) => e.toProps());
      expect(changes).toHaveLength(3);
      // The first change is the creation; then the old one is ended before the new one opens,
      // so the partial unique index on open enrollments never sees two at once.
      expect(changes[1]).toMatchObject({ id: first?.id, endedAt: later.now() });
      expect(changes[2]).toMatchObject({ circleId: 'circle-b', endedAt: null });
    });

    it('is a no-op for the current circle', () => {
      const created = newStudent();
      const student = Student.restore(created.toProps(), created.openEnrollment?.toProps() ?? null);
      expect(() => student.moveTo(circle, clock)).not.toThrow();
      expect(student.enrollmentChanges()).toEqual([]);
    });

    it('refuses a circle in another mosque with 400 CIRCLE_NOT_IN_MOSQUE', () => {
      const student = newStudent();
      expect(() =>
        student.moveTo({ id: 'elsewhere', mosqueId: 'mosque-2', isActive: true }, clock),
      ).toThrow(expect.objectContaining({ code: 'CIRCLE_NOT_IN_MOSQUE', kind: 'validation' }));
    });

    it('refuses an archived target circle with 409 CIRCLE_ARCHIVED', () => {
      expect(() => newStudent().moveTo({ ...sibling, isActive: false }, clock)).toThrow(
        expect.objectContaining({ code: 'CIRCLE_ARCHIVED', kind: 'conflict' }),
      );
    });
  });

  describe('transferTo', () => {
    const away: CirclePlacement = { id: 'circle-x', mosqueId: 'mosque-2', isActive: true };

    it('ends the open enrollment and opens one in the other mosque, ended first', () => {
      const student = newStudent();
      const first = student.openEnrollment;
      const later = new FixedClock(new Date('2026-11-20T08:00:00Z'));
      student.transferTo('mosque-2', away, later);

      expect(student.currentCircleId).toBe('circle-x');
      expect(student.currentMosqueId).toBe('mosque-2');
      const changes = student.enrollmentChanges().map((e) => e.toProps());
      expect(changes).toHaveLength(3);
      expect(changes[1]).toMatchObject({
        id: first?.id,
        mosqueId: 'mosque-1',
        endedAt: later.now(),
      });
      expect(changes[2]).toMatchObject({
        circleId: 'circle-x',
        mosqueId: 'mosque-2',
        startedAt: later.now(),
        endedAt: null,
      });
    });

    it("refuses the student's current mosque with 400 SAME_MOSQUE (that is a move)", () => {
      expect(() => newStudent().transferTo('mosque-1', sibling, clock)).toThrow(
        expect.objectContaining({ code: 'SAME_MOSQUE', kind: 'validation' }),
      );
    });

    it('refuses a circle outside the target mosque with 400 CIRCLE_NOT_IN_MOSQUE', () => {
      expect(() => newStudent().transferTo('mosque-3', away, clock)).toThrow(
        expect.objectContaining({ code: 'CIRCLE_NOT_IN_MOSQUE', kind: 'validation' }),
      );
    });

    it('refuses an archived target circle with 409 CIRCLE_ARCHIVED', () => {
      expect(() =>
        newStudent().transferTo('mosque-2', { ...away, isActive: false }, clock),
      ).toThrow(expect.objectContaining({ code: 'CIRCLE_ARCHIVED', kind: 'conflict' }));
    });

    it('refuses a deactivated student with 409 STUDENT_INACTIVE', () => {
      const student = newStudent();
      student.deactivate(clock);
      expect(() => student.transferTo('mosque-2', away, clock)).toThrow(
        expect.objectContaining({ code: 'STUDENT_INACTIVE', kind: 'conflict' }),
      );
    });
  });

  describe('deactivate', () => {
    it('ends the enrollment, leaves the circle and keeps the last mosque', () => {
      const student = newStudent();
      const later = new FixedClock(new Date('2026-12-01T00:00:00Z'));
      student.deactivate(later);
      expect(student.toProps()).toMatchObject({
        status: 'INACTIVE',
        currentCircleId: null,
        currentMosqueId: 'mosque-1',
      });
      expect(student.openEnrollment).toBeNull();
      expect(student.enrollmentChanges().at(-1)?.toProps().endedAt).toEqual(later.now());
    });

    it('is idempotent', () => {
      const student = newStudent();
      student.deactivate(clock);
      const changes = student.enrollmentChanges().length;
      student.deactivate(clock);
      expect(student.enrollmentChanges()).toHaveLength(changes);
    });

    it('then refuses rename and move with 409 STUDENT_INACTIVE', () => {
      const student = newStudent();
      student.deactivate(clock);
      const inactive = expect.objectContaining({ code: 'STUDENT_INACTIVE', kind: 'conflict' });
      expect(() => student.rename('New')).toThrow(inactive);
      expect(() => student.moveTo(sibling, clock)).toThrow(inactive);
      expect(() => student.assertActive()).toThrow(inactive);
    });
  });

  describe('restore', () => {
    it('round-trips an active student with its open enrollment', () => {
      const original = newStudent();
      const restored = Student.restore(
        original.toProps(),
        original.openEnrollment?.toProps() ?? null,
      );
      expect(restored.toProps()).toEqual(original.toProps());
      expect(restored.openEnrollment?.toProps()).toEqual(original.openEnrollment?.toProps());
      expect(restored.enrollmentChanges()).toEqual([]);
    });

    it('refuses stored data that breaks the one-open-enrollment invariant', () => {
      const original = newStudent();
      expect(() => Student.restore(original.toProps(), null)).toThrow(/invariant/);
      const inactive = {
        ...original.toProps(),
        status: 'INACTIVE' as const,
        currentCircleId: null,
      };
      expect(() => Student.restore(inactive, original.openEnrollment?.toProps() ?? null)).toThrow(
        /invariant/,
      );
      expect(() =>
        Student.restore(
          { ...original.toProps(), currentCircleId: 'circle-b' },
          original.openEnrollment?.toProps() ?? null,
        ),
      ).toThrow(/invariant/);
    });
  });
});
