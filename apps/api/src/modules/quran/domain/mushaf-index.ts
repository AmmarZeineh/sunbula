import type { MushafDataset } from 'quran-data/src/model';
import { DomainError } from '../../../shared/domain/domain-error';
import type { AyahRange, AyahRef } from './ayah-ref';
import type { WordRef } from './word-ref';

/** Indexed read for values guaranteed present by dataset construction. */
function at<T>(arr: readonly T[], i: number): T {
  const v = arr[i];
  if (v === undefined) throw new Error(`Mushaf index corrupt at ${i}`);
  return v;
}

const TOTAL_PAGES_MESSAGE = 'page out of range';

/** The words of one ayah that lie on one page. */
export interface AyahSpan {
  globalIndex: number;
  words: number;
}

/** First and last global ayah index of a surah, inclusive. */
export interface GlobalSpan {
  first: number;
  last: number;
}

/** Read-only, precomputed lookups over the canonical Madani mushaf dataset. */
export class MushafIndex {
  readonly totalWords: number;
  readonly ayahCount: number;
  readonly pageCount: number;
  readonly surahCount: number;

  /** surah number → global index of its ayah 1 minus 1; index 0 unused. */
  private readonly surahOffset: number[] = [0];
  private readonly surahAyahCount: number[] = [0];
  private readonly surahNames: string[] = [''];
  /** global index → ayah data; index 0 unused. */
  private readonly ayahRefs: AyahRef[] = [{ surah: 0, ayah: 0 }];
  private readonly ayahWordCount: number[] = [0];
  private readonly ayahFirstPage: number[] = [0];
  private readonly ayahLastPage: number[] = [0];
  private readonly juzStart: number[] = [0];
  private readonly juzEnd: number[] = [0];
  private readonly pageWords: WordRef[][] = [[]];
  /** page → the ayahs it touches, in mushaf order, with their word count on the page. */
  private readonly pageAyahSpans: AyahSpan[][] = [[]];

  constructor(dataset: MushafDataset) {
    let offset = 0;
    for (const s of dataset.surahs) {
      this.surahOffset[s.number] = offset;
      this.surahAyahCount[s.number] = s.ayahCount;
      this.surahNames[s.number] = s.nameAr;
      offset += s.ayahCount;
    }
    for (const a of dataset.ayahs) {
      this.ayahRefs[a.globalIndex] = { surah: a.surah, ayah: a.ayah };
      this.ayahWordCount[a.globalIndex] = a.wordCount;
      this.juzStart[a.juz] ??= a.globalIndex;
      this.juzEnd[a.juz] = a.globalIndex;
    }
    for (const p of dataset.pages) {
      this.pageWords[p.page] = [];
      this.pageAyahSpans[p.page] = [];
    }
    for (const w of dataset.words) {
      const g = at(this.surahOffset, w.surah) + w.ayah;
      this.ayahFirstPage[g] ??= w.page;
      this.ayahLastPage[g] = w.page;
      at(this.pageWords, w.page).push({ surah: w.surah, ayah: w.ayah, word: w.wordIndex });
      const spans = at(this.pageAyahSpans, w.page);
      const last = spans.at(-1);
      if (last?.globalIndex === g) last.words += 1;
      else spans.push({ globalIndex: g, words: 1 });
    }
    this.totalWords = dataset.words.length;
    this.ayahCount = dataset.ayahs.length;
    this.pageCount = dataset.pages.length;
    this.surahCount = dataset.surahs.length;
  }

  globalIndex(ref: AyahRef): number {
    const count = Number.isInteger(ref.surah) ? this.surahAyahCount[ref.surah] : undefined;
    if (count === undefined || !Number.isInteger(ref.ayah) || ref.ayah < 1 || ref.ayah > count) {
      throw new DomainError('INVALID_AYAH', `No ayah ${ref.surah}:${ref.ayah}`, 'validation');
    }
    return at(this.surahOffset, ref.surah) + ref.ayah;
  }

  assertWord(ref: WordRef): void {
    const count = this.wordCountOfAyah(this.globalIndex(ref));
    if (!Number.isInteger(ref.word) || ref.word < 1 || ref.word > count) {
      throw new DomainError(
        'INVALID_WORD',
        `No word ${ref.word} in ayah ${ref.surah}:${ref.ayah}`,
        'validation',
      );
    }
  }

  assertRange(r: AyahRange): void {
    if (this.globalIndex(r.from) > this.globalIndex(r.to)) {
      throw new DomainError('INVALID_RANGE', 'Range start is after its end', 'validation');
    }
  }

  inRange(w: WordRef, r: AyahRange): boolean {
    const g = this.globalIndex(w);
    return g >= this.globalIndex(r.from) && g <= this.globalIndex(r.to);
  }

  /** Pages touched by the range, ascending and distinct. */
  pagesOf(r: AyahRange): number[] {
    this.assertRange(r);
    const first = at(this.ayahFirstPage, this.globalIndex(r.from));
    const last = at(this.ayahLastPage, this.globalIndex(r.to));
    return Array.from({ length: last - first + 1 }, (_, i) => first + i);
  }

  juzRange(juz: number): AyahRange {
    const start = Number.isInteger(juz) && juz >= 1 ? this.juzStart[juz] : undefined;
    if (start === undefined) {
      throw new DomainError('INVALID_JUZ', `No juz ${juz}`, 'validation');
    }
    return { from: at(this.ayahRefs, start), to: at(this.ayahRefs, at(this.juzEnd, juz)) };
  }

  surahRange(surah: number): AyahRange {
    this.assertSurah(surah);
    return {
      from: { surah, ayah: 1 },
      to: { surah, ayah: at(this.surahAyahCount, surah) },
    };
  }

  surahNameAr(surah: number): string {
    this.assertSurah(surah);
    return at(this.surahNames, surah);
  }

  wordsOfPage(page: number): readonly WordRef[] {
    const words = Number.isInteger(page) ? this.pageWords[page] : undefined;
    if (words === undefined) {
      throw new DomainError('INVALID_RANGE', `${TOTAL_PAGES_MESSAGE}: ${page}`, 'validation');
    }
    return words;
  }

  /** The ayahs the page touches, in mushaf order, each with its number of words on the page. */
  ayahSpansOfPage(page: number): readonly AyahSpan[] {
    const spans = Number.isInteger(page) && page >= 1 ? this.pageAyahSpans[page] : undefined;
    if (spans === undefined) {
      throw new DomainError('INVALID_RANGE', `${TOTAL_PAGES_MESSAGE}: ${page}`, 'validation');
    }
    return spans;
  }

  surahSpan(surah: number): GlobalSpan {
    this.assertSurah(surah);
    const offset = at(this.surahOffset, surah);
    return { first: offset + 1, last: offset + at(this.surahAyahCount, surah) };
  }

  wordCountOfAyah(globalIndex: number): number {
    const count = Number.isInteger(globalIndex) ? this.ayahWordCount[globalIndex] : undefined;
    if (count === undefined || globalIndex < 1) {
      throw new DomainError(
        'INVALID_AYAH',
        `No ayah with global index ${globalIndex}`,
        'validation',
      );
    }
    return count;
  }

  private assertSurah(surah: number): void {
    if (!Number.isInteger(surah) || surah < 1 || this.surahAyahCount[surah] === undefined) {
      throw new DomainError('INVALID_SURAH', `No surah ${surah}`, 'validation');
    }
  }
}
