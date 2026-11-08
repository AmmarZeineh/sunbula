import { sharedMushafIndex } from '../../../../test/support/mushaf';
import { parsePaperHistoryItems, rangeOfItem } from './paper-history-item';

const mushaf = sharedMushafIndex();

describe('paper history items', () => {
  it('maps a juz and a surah to their whole ayah range', () => {
    expect(rangeOfItem(mushaf, { kind: 'JUZ', number: 30 })).toEqual({
      from: { surah: 78, ayah: 1 },
      to: { surah: 114, ayah: 6 },
    });
    expect(rangeOfItem(mushaf, { kind: 'SURAH', number: 2 })).toEqual({
      from: { surah: 2, ayah: 1 },
      to: { surah: 2, ayah: 286 },
    });
  });

  it.each([0, 31, 1.5])('rejects juz %p with INVALID_JUZ', (number) => {
    expect(() => parsePaperHistoryItems(mushaf, [{ kind: 'JUZ', number }])).toThrow(
      expect.objectContaining({ code: 'INVALID_JUZ', kind: 'validation' }),
    );
  });

  it.each([0, 115])('rejects surah %p with INVALID_SURAH', (number) => {
    expect(() => parsePaperHistoryItems(mushaf, [{ kind: 'SURAH', number }])).toThrow(
      expect.objectContaining({ code: 'INVALID_SURAH', kind: 'validation' }),
    );
  });

  it('collapses repeated items, keeping first-seen order; juz 1 and surah 1 differ', () => {
    expect(
      parsePaperHistoryItems(mushaf, [
        { kind: 'SURAH', number: 1 },
        { kind: 'JUZ', number: 1 },
        { kind: 'SURAH', number: 1 },
        { kind: 'JUZ', number: 30 },
        { kind: 'JUZ', number: 1 },
      ]),
    ).toEqual([
      { kind: 'SURAH', number: 1 },
      { kind: 'JUZ', number: 1 },
      { kind: 'JUZ', number: 30 },
    ]);
  });
});
