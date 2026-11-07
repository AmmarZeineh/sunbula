import { sharedMushafIndex } from '../../../../test/support/mushaf';
import { type AyahRange, MushafIndex } from '../../quran';
import { calculateProgress, memorizedWordCount } from './progress-calculator';

const idx = sharedMushafIndex();

const range = (from: [number, number], to: [number, number]): AyahRange => ({
  from: { surah: from[0], ayah: from[1] },
  to: { surah: to[0], ayah: to[1] },
});
const NABA_1_40 = range([78, 1], [78, 40]);

/** Words on the pages, counted from the mushaf's word list. */
const wordsOnPages = (first: number, last: number) => {
  let n = 0;
  for (let p = first; p <= last; p++) n += idx.wordsOfPage(p).length;
  return n;
};

describe('calculateProgress', () => {
  it('empty → 0%, all NONE', () => {
    const progress = calculateProgress([], idx);
    expect(progress.memorizedWords).toBe(0);
    expect(progress.totalWords).toBe(idx.totalWords);
    expect(progress.percent).toBe(0);
    expect(progress.pages).toHaveLength(604);
    expect(progress.pages.every((s) => s === 'NONE')).toBe(true);
    expect(progress.surahs).toHaveLength(114);
    expect(progress.surahs[0]).toEqual({ surah: 1, status: 'NONE' });
    expect(progress.surahs.every((s) => s.status === 'NONE')).toBe(true);
  });

  it('juz 30 from paper → pages 582..604 FULL, surah 78..114 FULL', () => {
    const progress = calculateProgress([idx.juzRange(30)], idx);
    progress.pages.forEach((status, i) => {
      expect({ page: i + 1, status }).toEqual({
        page: i + 1,
        status: i + 1 >= 582 ? 'FULL' : 'NONE',
      });
    });
    for (const { surah, status } of progress.surahs) {
      expect({ surah, status }).toEqual({ surah, status: surah >= 78 ? 'FULL' : 'NONE' });
    }
    const words = wordsOnPages(582, 604);
    expect(progress.memorizedWords).toBe(words);
    expect(progress.percent).toBe(Math.round((words * 1000) / idx.totalWords) / 10);
  });

  it('overlapping ranges are not double counted', () => {
    const once = calculateProgress([NABA_1_40], idx);
    const overlapping = calculateProgress(
      [NABA_1_40, range([78, 10], [78, 20]), range([78, 30], [79, 5]), NABA_1_40],
      idx,
    );
    const naba79 = calculateProgress([range([78, 1], [79, 5])], idx);
    expect(once.memorizedWords).toBeGreaterThan(0);
    expect(overlapping).toEqual(naba79);
    expect(memorizedWordCount([NABA_1_40, NABA_1_40], idx)).toBe(once.memorizedWords);
  });

  it('78:1–78:20 makes page 582 PARTIAL or FULL according to the words on it, 583 NONE', () => {
    const progress = calculateProgress([range([78, 1], [78, 20])], idx);
    const allOn582 = idx.wordsOfPage(582).every((w) => w.surah === 78 && w.ayah <= 20);
    expect(progress.pages[581]).toBe(allOn582 ? 'FULL' : 'PARTIAL');
    expect(progress.pages[582]).toBe('NONE');
    expect(progress.pages[580]).toBe('NONE');
    expect(progress.surahs[77]).toEqual({ surah: 78, status: 'PARTIAL' });
    let words = 0;
    for (
      let g = idx.globalIndex({ surah: 78, ayah: 1 });
      g <= idx.globalIndex({ surah: 78, ayah: 20 });
      g++
    ) {
      words += idx.wordCountOfAyah(g);
    }
    expect(progress.memorizedWords).toBe(words);
  });

  it('an ayah spanning two pages counts on both, by its words on each', () => {
    // The Madani mushaf ends every page on an ayah end, so a two-ayah mushaf shows the rule:
    // ayah 1 has 2 words on page 1 and 1 on page 2; ayah 2 has 2 words on page 2.
    const word = (ayah: number, wordIndex: number, page: number) => ({
      surah: 1,
      ayah,
      wordIndex,
      page,
      line: 1,
      text: 'w',
    });
    const tiny = new MushafIndex({
      version: 'madani-hafs-v1',
      surahs: [{ number: 1, nameAr: 'س', ayahCount: 2 }],
      ayahs: [1, 2].map((ayah) => ({
        surah: 1,
        ayah,
        globalIndex: ayah,
        juz: 1,
        textUthmani: 'a',
        wordCount: ayah === 1 ? 3 : 2,
      })),
      words: [word(1, 1, 1), word(1, 2, 1), word(1, 3, 2), word(2, 1, 2), word(2, 2, 2)],
      pages: [
        { page: 1, lineCount: 1 },
        { page: 2, lineCount: 1 },
      ],
    });
    expect(calculateProgress([range([1, 1], [1, 1])], tiny)).toEqual({
      memorizedWords: 3,
      totalWords: 5,
      percent: 60,
      pages: ['FULL', 'PARTIAL'],
      surahs: [{ surah: 1, status: 'PARTIAL' }],
    });
    expect(calculateProgress([range([1, 2], [1, 2])], tiny).pages).toEqual(['NONE', 'PARTIAL']);
  });

  it('the whole mushaf → 100%, everything FULL', () => {
    const progress = calculateProgress([range([1, 1], [114, 6])], idx);
    expect(progress.memorizedWords).toBe(idx.totalWords);
    expect(progress.percent).toBe(100);
    expect(progress.pages.every((s) => s === 'FULL')).toBe(true);
    expect(progress.surahs.every((s) => s.status === 'FULL')).toBe(true);
  });

  it('percent is rounded half-up to one decimal', () => {
    // Al-Fatiha alone is a tiny share of the mushaf; percent keeps one decimal.
    const progress = calculateProgress([idx.surahRange(1)], idx);
    const exact = (progress.memorizedWords / idx.totalWords) * 100;
    expect(progress.percent).toBe(Math.floor(exact * 10 + 0.5) / 10);
  });
});
