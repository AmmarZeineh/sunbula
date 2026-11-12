import { FixedClock } from '../../../test/support/fixed-clock';
import { EditWindow } from './edit-window';

const recorder = { accountId: 'teacher' };
const someoneElse = { accountId: 'other' };
const record = {
  recordedBy: 'teacher',
  recordedAt: new Date('2026-11-04T10:00:00Z'),
  mosqueId: 'mosque',
};

const at = (iso: string) => new FixedClock(new Date(iso));

describe('EditWindow.assertCanEdit', () => {
  it('lets the recorder edit up to exactly 24 hours after recordedAt', () => {
    expect(() =>
      EditWindow.assertCanEdit(recorder, record, false, at('2026-11-05T10:00:00Z')),
    ).not.toThrow();
  });

  it('refuses the recorder after 24 hours → 403 EDIT_WINDOW_CLOSED', () => {
    expect(() =>
      EditWindow.assertCanEdit(recorder, record, false, at('2026-11-05T10:00:00.001Z')),
    ).toThrow(expect.objectContaining({ code: 'EDIT_WINDOW_CLOSED', kind: 'forbidden' }));
  });

  it("lets the manager of the record's mosque edit at any time, recorder or not", () => {
    for (const actor of [recorder, someoneElse]) {
      expect(() =>
        EditWindow.assertCanEdit(actor, record, true, at('2027-06-01T00:00:00Z')),
      ).not.toThrow();
    }
  });

  it('refuses anyone who is neither the recorder nor the manager → 403 NOT_ALLOWED', () => {
    expect(() =>
      EditWindow.assertCanEdit(someoneElse, record, false, at('2026-11-04T10:00:01Z')),
    ).toThrow(expect.objectContaining({ code: 'NOT_ALLOWED', kind: 'forbidden' }));
  });

  it("assertCanEditAt measures the window to the correction's own time, not now", () => {
    expect(() =>
      EditWindow.assertCanEditAt(recorder, record, false, new Date('2026-11-05T10:00:00Z')),
    ).not.toThrow();
    expect(() =>
      EditWindow.assertCanEditAt(recorder, record, false, new Date('2026-11-05T10:00:00.001Z')),
    ).toThrow(expect.objectContaining({ code: 'EDIT_WINDOW_CLOSED' }));
  });
});
