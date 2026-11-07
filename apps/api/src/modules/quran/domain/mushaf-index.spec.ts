import { sharedMushafIndex } from '../../../../test/support/mushaf';

const idx = sharedMushafIndex();

describe('MushafIndex', () => {
  it('global index of 1:1 is 1 and 114:6 is 6236', () => {
    expect(idx.globalIndex({ surah: 1, ayah: 1 })).toBe(1);
    expect(idx.globalIndex({ surah: 114, ayah: 6 })).toBe(6236);
  });

  it.each([
    [2, 287],
    [0, 1],
    [115, 1],
    [1, 0],
    [1.5, 1],
  ])('rejects %i:%i', (surah, ayah) => {
    expect(() => idx.globalIndex({ surah, ayah })).toThrow(
      expect.objectContaining({ code: 'INVALID_AYAH', kind: 'validation' }),
    );
  });

  it('assertWord accepts real words and rejects word 0 and words past the ayah end', () => {
    expect(() => idx.assertWord({ surah: 1, ayah: 1, word: 4 })).not.toThrow();
    for (const word of [0, 5]) {
      expect(() => idx.assertWord({ surah: 1, ayah: 1, word })).toThrow(
        expect.objectContaining({ code: 'INVALID_WORD' }),
      );
    }
    expect(() => idx.assertWord({ surah: 2, ayah: 287, word: 1 })).toThrow(
      expect.objectContaining({ code: 'INVALID_AYAH' }),
    );
  });

  it('rejects reversed range 78:10 → 78:1', () => {
    expect(() =>
      idx.assertRange({ from: { surah: 78, ayah: 10 }, to: { surah: 78, ayah: 1 } }),
    ).toThrow(expect.objectContaining({ code: 'INVALID_RANGE', kind: 'validation' }));
    expect(() =>
      idx.assertRange({ from: { surah: 78, ayah: 1 }, to: { surah: 78, ayah: 1 } }),
    ).not.toThrow();
  });

  it('pagesOf An-Naba 1–40 is [582, 583]', () => {
    expect(idx.pagesOf({ from: { surah: 78, ayah: 1 }, to: { surah: 78, ayah: 40 } })).toEqual([
      582, 583,
    ]);
  });

  it('juzRange(30) is 78:1 → 114:6; juzRange(1) is 1:1 → 2:141', () => {
    const r = idx.juzRange(30);
    expect(r.from).toEqual({ surah: 78, ayah: 1 });
    expect(r.to).toEqual({ surah: 114, ayah: 6 });
    expect(idx.juzRange(1)).toEqual({
      from: { surah: 1, ayah: 1 },
      to: { surah: 2, ayah: 141 },
    });
    for (const j of [0, 31]) {
      expect(() => idx.juzRange(j)).toThrow(expect.objectContaining({ code: 'INVALID_JUZ' }));
    }
  });

  it('surahRange, surahNameAr and invalid surah', () => {
    expect(idx.surahRange(1)).toEqual({ from: { surah: 1, ayah: 1 }, to: { surah: 1, ayah: 7 } });
    expect(idx.surahNameAr(1).length).toBeGreaterThan(0);
    expect(() => idx.surahRange(115)).toThrow(expect.objectContaining({ code: 'INVALID_SURAH' }));
    expect(() => idx.surahNameAr(0)).toThrow(expect.objectContaining({ code: 'INVALID_SURAH' }));
  });

  it('inRange is false for 79:1 word 1 against 78:1–78:40, true inside and on the edges', () => {
    const r = { from: { surah: 78, ayah: 1 }, to: { surah: 78, ayah: 40 } };
    expect(idx.inRange({ surah: 79, ayah: 1, word: 1 }, r)).toBe(false);
    expect(idx.inRange({ surah: 77, ayah: 50, word: 1 }, r)).toBe(false);
    expect(idx.inRange({ surah: 78, ayah: 1, word: 1 }, r)).toBe(true);
    expect(idx.inRange({ surah: 78, ayah: 40, word: 1 }, r)).toBe(true);
  });

  it('wordsOfPage and wordCountOfAyah are consistent with totalWords', () => {
    expect(idx.wordCountOfAyah(1)).toBe(4);
    let sum = 0;
    for (let p = 1; p <= 604; p++) sum += idx.wordsOfPage(p).length;
    expect(sum).toBe(idx.totalWords);
    expect(idx.wordsOfPage(1)[0]).toEqual({ surah: 1, ayah: 1, word: 1 });
    expect(() => idx.wordsOfPage(605)).toThrow(expect.objectContaining({ code: 'INVALID_RANGE' }));
  });

  it('counts 6236 ayahs, 604 pages and 114 surahs', () => {
    expect(idx.ayahCount).toBe(6236);
    expect(idx.pageCount).toBe(604);
    expect(idx.surahCount).toBe(114);
  });

  it('ayahSpansOfPage gives each ayah touched by the page with its word count there', () => {
    expect(idx.ayahSpansOfPage(1)).toEqual(
      [1, 2, 3, 4, 5, 6, 7].map((g) => ({ globalIndex: g, words: idx.wordCountOfAyah(g) })),
    );
    let sum = 0;
    const perAyah = new Map<number, number>();
    for (let p = 1; p <= idx.pageCount; p++) {
      const spans = idx.ayahSpansOfPage(p);
      expect(spans.reduce((n, s) => n + s.words, 0)).toBe(idx.wordsOfPage(p).length);
      for (const s of spans)
        perAyah.set(s.globalIndex, (perAyah.get(s.globalIndex) ?? 0) + s.words);
      sum += spans.length;
    }
    expect(sum).toBeGreaterThanOrEqual(idx.ayahCount);
    for (let g = 1; g <= idx.ayahCount; g++) expect(perAyah.get(g)).toBe(idx.wordCountOfAyah(g));
    expect(() => idx.ayahSpansOfPage(0)).toThrow(
      expect.objectContaining({ code: 'INVALID_RANGE' }),
    );
  });

  it('surahSpan is the global index span of the surah', () => {
    expect(idx.surahSpan(1)).toEqual({ first: 1, last: 7 });
    expect(idx.surahSpan(114)).toEqual({ first: 6231, last: 6236 });
    expect(() => idx.surahSpan(0)).toThrow(expect.objectContaining({ code: 'INVALID_SURAH' }));
  });
});
