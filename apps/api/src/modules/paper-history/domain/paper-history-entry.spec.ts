import { FixedClock } from '../../../../test/support/fixed-clock';
import { PaperHistoryEntry } from './paper-history-entry';

const clock = new FixedClock(new Date('2026-11-07T10:00:00Z'));

describe('PaperHistoryEntry', () => {
  it('is recorded active with the mosque snapshot and who entered it', () => {
    const entry = PaperHistoryEntry.record(
      { studentId: 's', mosqueId: 'm', item: { kind: 'JUZ', number: 30 }, enteredBy: 't' },
      clock,
    );
    expect(entry.toProps()).toEqual({
      id: expect.any(String),
      studentId: 's',
      mosqueId: 'm',
      kind: 'JUZ',
      number: 30,
      enteredBy: 't',
      enteredAt: clock.now(),
      revokedAt: null,
      revokedBy: null,
    });
    expect(entry.isActive).toBe(true);
    expect(entry.matches({ kind: 'JUZ', number: 30 })).toBe(true);
    expect(entry.matches({ kind: 'SURAH', number: 30 })).toBe(false);
  });

  it('is revoked once, keeping the first revocation', () => {
    const entry = PaperHistoryEntry.record(
      { studentId: 's', mosqueId: 'm', item: { kind: 'SURAH', number: 1 }, enteredBy: 't' },
      clock,
    );
    entry.revoke('manager', clock);
    entry.revoke('other', new FixedClock(new Date('2027-01-01T00:00:00Z')));
    expect(entry.isActive).toBe(false);
    expect(entry.toProps()).toMatchObject({ revokedAt: clock.now(), revokedBy: 'manager' });
  });
});
