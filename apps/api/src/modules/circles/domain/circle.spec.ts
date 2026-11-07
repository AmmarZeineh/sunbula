import { FixedClock } from '../../../../test/support/fixed-clock';
import type { DomainError } from '../../../shared/domain/domain-error';
import { Circle, CIRCLE_NAME_MAX_LENGTH } from './circle';

const clock = new FixedClock(new Date('2026-11-07T10:00:00Z'));

function create(overrides: { name?: string; scheduleDays?: number[] } = {}): Circle {
  return Circle.create(
    {
      mosqueId: 'mosque-1',
      name: overrides.name ?? 'Juz Amma',
      teacherAccountId: 'teacher-1',
      scheduleDays: overrides.scheduleDays ?? [3, 0, 1],
    },
    clock,
  );
}

describe('Circle', () => {
  it('creates an active circle with a trimmed name and sorted schedule days', () => {
    const circle = create({ name: '  Juz Amma ' });
    expect(circle.id).toEqual(expect.any(String));
    expect(circle.toProps()).toEqual({
      id: circle.id,
      mosqueId: 'mosque-1',
      name: 'Juz Amma',
      teacherAccountId: 'teacher-1',
      scheduleDays: [0, 1, 3],
      status: 'ACTIVE',
      createdAt: new Date('2026-11-07T10:00:00Z'),
      archivedAt: null,
    });
    expect(circle.isActive).toBe(true);
  });

  it.each(['', '   ', 'x'.repeat(CIRCLE_NAME_MAX_LENGTH + 1)])(
    'rejects the name %j with INVALID_CIRCLE_NAME',
    (name) => {
      expect(() => create({ name })).toThrow(
        expect.objectContaining<Partial<DomainError>>({
          code: 'INVALID_CIRCLE_NAME',
          kind: 'validation',
        }),
      );
    },
  );

  it('accepts a name of exactly the maximum length', () => {
    expect(create({ name: 'x'.repeat(CIRCLE_NAME_MAX_LENGTH) }).name).toHaveLength(
      CIRCLE_NAME_MAX_LENGTH,
    );
  });

  it.each([[[]], [[7]], [[-1]], [[1.5]], [[2, 2]], [[0, 1, 2, 3, 4, 5, 6, 0]]])(
    'rejects the schedule %j with INVALID_SCHEDULE_DAYS',
    (scheduleDays) => {
      expect(() => create({ scheduleDays })).toThrow(
        expect.objectContaining<Partial<DomainError>>({
          code: 'INVALID_SCHEDULE_DAYS',
          kind: 'validation',
        }),
      );
    },
  );

  it('accepts every day of the week', () => {
    expect(create({ scheduleDays: [6, 5, 4, 3, 2, 1, 0] }).scheduleDays).toEqual([
      0, 1, 2, 3, 4, 5, 6,
    ]);
  });

  it('renames, reschedules and changes the teacher while active', () => {
    const circle = create();
    circle.rename(' Al-Baqarah ');
    circle.reschedule([5]);
    circle.assignTeacher('teacher-2');
    expect(circle.toProps()).toMatchObject({
      name: 'Al-Baqarah',
      scheduleDays: [5],
      teacherAccountId: 'teacher-2',
    });
  });

  it('does not keep a reference to the caller’s schedule array', () => {
    const days = [1, 2];
    const circle = create({ scheduleDays: days });
    days.push(3);
    expect(circle.scheduleDays).toEqual([1, 2]);
  });

  it('archives idempotently, keeping the first archive time', () => {
    const circle = create();
    circle.archive(clock);
    const later = new FixedClock(new Date('2026-11-08T10:00:00Z'));
    circle.archive(later);
    expect(circle.status).toBe('ARCHIVED');
    expect(circle.isActive).toBe(false);
    expect(circle.archivedAt).toEqual(new Date('2026-11-07T10:00:00Z'));
  });

  it('refuses changes to an archived circle with CIRCLE_ARCHIVED', () => {
    const circle = create();
    circle.archive(clock);
    const archived = expect.objectContaining<Partial<DomainError>>({
      code: 'CIRCLE_ARCHIVED',
      kind: 'conflict',
    });
    expect(() => circle.rename('New')).toThrow(archived);
    expect(() => circle.reschedule([1])).toThrow(archived);
    expect(() => circle.assignTeacher('teacher-2')).toThrow(archived);
    expect(() => circle.assertActive()).toThrow(archived);
  });
});
