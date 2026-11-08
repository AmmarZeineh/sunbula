import { FixedClock } from '../../../../test/support/fixed-clock';
import type { DomainError } from '../../../shared/domain/domain-error';
import { Mosque, MOSQUE_NAME_MAX_LENGTH } from './mosque';

const clock = new FixedClock(new Date('2026-11-07T10:00:00Z'));

function invalidName(): Partial<DomainError> {
  return { code: 'INVALID_MOSQUE_NAME', kind: 'validation' };
}

describe('Mosque', () => {
  it('creates an active mosque with a trimmed name and its manager', () => {
    const mosque = Mosque.create('  Al-Noor ', 'manager-1', clock);
    expect(mosque.id).toEqual(expect.any(String));
    expect(mosque.name).toBe('Al-Noor');
    expect(mosque.status).toBe('ACTIVE');
    expect(mosque.isActive).toBe(true);
    expect(mosque.managerAccountId).toBe('manager-1');
    expect(mosque.createdAt).toEqual(new Date('2026-11-07T10:00:00Z'));
    expect(mosque.deactivatedAt).toBeNull();
  });

  it.each(['', '   ', 'x'.repeat(MOSQUE_NAME_MAX_LENGTH + 1)])(
    'rejects the name %j with INVALID_MOSQUE_NAME',
    (name) => {
      expect(() => Mosque.create(name, 'manager-1', clock)).toThrow(
        expect.objectContaining(invalidName()),
      );
    },
  );

  it('accepts a name of exactly the maximum length', () => {
    const name = 'x'.repeat(MOSQUE_NAME_MAX_LENGTH);
    expect(Mosque.create(name, 'manager-1', clock).name).toBe(name);
  });

  it('renames with the same rules', () => {
    const mosque = Mosque.create('Old', 'manager-1', clock);
    mosque.rename(' New ');
    expect(mosque.name).toBe('New');
    expect(() => mosque.rename(' ')).toThrow(expect.objectContaining(invalidName()));
    expect(mosque.name).toBe('New');
  });

  it('deactivates once, keeping the first timestamp on repeat', () => {
    const mosque = Mosque.create('Al-Noor', 'manager-1', clock);
    mosque.deactivate(new FixedClock(new Date('2026-11-08T00:00:00Z')));
    mosque.deactivate(new FixedClock(new Date('2026-11-09T00:00:00Z')));
    expect(mosque.status).toBe('DEACTIVATED');
    expect(mosque.isActive).toBe(false);
    expect(mosque.deactivatedAt).toEqual(new Date('2026-11-08T00:00:00Z'));
  });

  it('reactivates and clears deactivatedAt; reactivating an active mosque is a no-op', () => {
    const mosque = Mosque.create('Al-Noor', 'manager-1', clock);
    mosque.reactivate();
    expect(mosque.status).toBe('ACTIVE');
    mosque.deactivate(clock);
    mosque.reactivate();
    expect(mosque.status).toBe('ACTIVE');
    expect(mosque.deactivatedAt).toBeNull();
  });

  it('replaces the manager', () => {
    const mosque = Mosque.create('Al-Noor', 'manager-1', clock);
    mosque.assignManager('manager-2');
    expect(mosque.managerAccountId).toBe('manager-2');
  });

  it('restores from stored props', () => {
    const props = {
      id: 'id-1',
      name: 'Al-Noor',
      status: 'DEACTIVATED' as const,
      managerAccountId: 'manager-1',
      createdAt: new Date('2026-01-01T00:00:00Z'),
      deactivatedAt: new Date('2026-02-01T00:00:00Z'),
    };
    const mosque = Mosque.restore(props);
    expect(mosque.toProps()).toEqual(props);
  });
});
