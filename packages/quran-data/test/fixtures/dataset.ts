import type { MushafDataset, MushafWord } from '../../src/model';

/**
 * Tiny synthetic 2-surah, 3-page dataset (not Quran text). Ayah texts use Tanzil-style
 * encoding (sukun U+0652, alef maqsura); word texts use QPC-style encoding (sukun U+06E1,
 * ya, open tanween U+08F1) so cross-source comparison must go through `normalize`.
 */
export const FIXTURE_COUNTS: readonly number[] = [3, 2];

const word = (
  surah: number,
  ayah: number,
  wordIndex: number,
  page: number,
  line: number,
  text: string,
): MushafWord => ({ surah, ayah, wordIndex, page, line, text });

export const fixture: MushafDataset = {
  version: 'madani-hafs-v1',
  surahs: [
    { number: 1, nameAr: 'الأولى', ayahCount: 3 },
    { number: 2, nameAr: 'الثانية', ayahCount: 2 },
  ],
  ayahs: [
    {
      surah: 1,
      ayah: 1,
      globalIndex: 1,
      juz: 1,
      textUthmani: 'قَالَ ٱلْمُعَلِّمُ دَرْسًا',
      wordCount: 3,
    },
    { surah: 1, ayah: 2, globalIndex: 2, juz: 1, textUthmani: 'كَتَبَ ٱلطَّالِبُ', wordCount: 2 },
    {
      surah: 1,
      ayah: 3,
      globalIndex: 3,
      juz: 1,
      textUthmani: 'فِى ٱلْمَدْرَسَةِ كِتَٰبٌ',
      wordCount: 3,
    },
    { surah: 2, ayah: 1, globalIndex: 4, juz: 2, textUthmani: 'سَمِعَ ٱلنَّاسُ', wordCount: 2 },
    {
      surah: 2,
      ayah: 2,
      globalIndex: 5,
      juz: 2,
      textUthmani: 'إِنَّ ٱلْعِلْمَ نُورٌ',
      wordCount: 3,
    },
  ],
  words: [
    word(1, 1, 1, 1, 2, 'قَالَ'),
    word(1, 1, 2, 1, 2, 'ٱلۡمُعَلِّمُ'),
    word(1, 1, 3, 1, 2, 'دَرۡسٗا'),
    word(1, 2, 1, 1, 3, 'كَتَبَ'),
    word(1, 2, 2, 1, 3, 'ٱلطَّالِبُ'),
    word(1, 3, 1, 2, 1, 'فِي'),
    word(1, 3, 2, 2, 1, 'ٱلۡمَدۡرَسَةِ'),
    word(1, 3, 3, 2, 2, 'كِتَٰبࣱ'),
    word(2, 1, 1, 3, 2, 'سَمِعَ'),
    word(2, 1, 2, 3, 2, 'ٱلنَّاسُ'),
    word(2, 2, 1, 3, 3, 'إِنَّ'),
    word(2, 2, 2, 3, 3, 'ٱلۡعِلۡمَ'),
    word(2, 2, 3, 3, 3, 'نُورٞ'),
  ],
  pages: [
    { page: 1, lineCount: 3 },
    { page: 2, lineCount: 2 },
    { page: 3, lineCount: 3 },
  ],
};

const clone = (ds: MushafDataset): MushafDataset => structuredClone(ds);

export function dropAyah(ds: MushafDataset, surah: number, ayah: number): MushafDataset {
  const out = clone(ds);
  out.ayahs = out.ayahs.filter((a) => !(a.surah === surah && a.ayah === ayah));
  out.words = out.words.filter((w) => !(w.surah === surah && w.ayah === ayah));
  return out;
}

export function alterWord(
  ds: MushafDataset,
  surah: number,
  ayah: number,
  wordIndex: number,
  text: string,
): MushafDataset {
  const out = clone(ds);
  const target = out.words.find(
    (w) => w.surah === surah && w.ayah === ayah && w.wordIndex === wordIndex,
  );
  if (!target) throw new Error(`fixture has no word ${surah}:${ayah}:${wordIndex}`);
  target.text = text;
  return out;
}

export function removePage(ds: MushafDataset, page: number): MushafDataset {
  const out = clone(ds);
  out.pages = out.pages.filter((p) => p.page !== page);
  return out;
}

/** Swaps the array positions of two words, so the list is no longer in mushaf order. */
export function swapWords(ds: MushafDataset, i: number, j: number): MushafDataset {
  const out = clone(ds);
  const a = out.words[i];
  const b = out.words[j];
  if (!a || !b) throw new Error(`fixture has no words at ${i} and ${j}`);
  out.words[i] = b;
  out.words[j] = a;
  return out;
}
