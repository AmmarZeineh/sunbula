import type { AyahRange, MushafIndex } from '../../quran';

/** How much of a page or surah is memorized, judged by its words. */
export type CoverageStatus = 'FULL' | 'PARTIAL' | 'NONE';

export interface SurahProgress {
  surah: number;
  status: CoverageStatus;
}

export interface Progress {
  memorizedWords: number;
  totalWords: number;
  /** memorizedWords / totalWords in percent, rounded half-up to one decimal; 0 when empty. */
  percent: number;
  /** One entry per mushaf page; index 0 is page 1. */
  pages: CoverageStatus[];
  /** One entry per surah, in order. */
  surahs: SurahProgress[];
}

/**
 * Which ayahs lie in any of the ranges, indexed by global ayah index (index 0 unused).
 * Ranges may overlap and come in any order; a difference array marks them in
 * O(ranges + ayahs).
 */
function coveredAyahs(ranges: readonly AyahRange[], mushaf: MushafIndex): boolean[] {
  const delta = new Array<number>(mushaf.ayahCount + 2).fill(0);
  for (const r of ranges) {
    mushaf.assertRange(r);
    const from = mushaf.globalIndex(r.from);
    const to = mushaf.globalIndex(r.to);
    delta[from] = (delta[from] ?? 0) + 1;
    delta[to + 1] = (delta[to + 1] ?? 0) - 1;
  }
  const covered = new Array<boolean>(mushaf.ayahCount + 1).fill(false);
  let depth = 0;
  for (let g = 1; g <= mushaf.ayahCount; g++) {
    depth += delta[g] ?? 0;
    covered[g] = depth > 0;
  }
  return covered;
}

function countWords(covered: readonly boolean[], mushaf: MushafIndex): number {
  let words = 0;
  for (let g = 1; g <= mushaf.ayahCount; g++) {
    if (covered[g] === true) words += mushaf.wordCountOfAyah(g);
  }
  return words;
}

function statusOf(memorized: number, total: number): CoverageStatus {
  if (memorized === 0) return 'NONE';
  return memorized === total ? 'FULL' : 'PARTIAL';
}

/** Words of the mushaf whose ayah lies in any of the ranges, overlaps counted once. */
export function memorizedWordCount(ranges: readonly AyahRange[], mushaf: MushafIndex): number {
  return countWords(coveredAyahs(ranges, mushaf), mushaf);
}

/**
 * Memorization progress: a word counts as memorized when its ayah lies in any of the ranges
 * (which may overlap). A page or surah is FULL when all of its words are memorized, PARTIAL
 * when some are, NONE otherwise; an ayah spanning two pages counts on each by its words there.
 */
export function calculateProgress(ranges: readonly AyahRange[], mushaf: MushafIndex): Progress {
  const covered = coveredAyahs(ranges, mushaf);
  const memorizedWords = countWords(covered, mushaf);

  const pages: CoverageStatus[] = [];
  for (let page = 1; page <= mushaf.pageCount; page++) {
    let total = 0;
    let memorized = 0;
    for (const span of mushaf.ayahSpansOfPage(page)) {
      total += span.words;
      if (covered[span.globalIndex] === true) memorized += span.words;
    }
    pages.push(statusOf(memorized, total));
  }

  const surahs: SurahProgress[] = [];
  for (let surah = 1; surah <= mushaf.surahCount; surah++) {
    const { first, last } = mushaf.surahSpan(surah);
    let total = 0;
    let memorized = 0;
    for (let g = first; g <= last; g++) {
      const words = mushaf.wordCountOfAyah(g);
      total += words;
      if (covered[g] === true) memorized += words;
    }
    surahs.push({ surah, status: statusOf(memorized, total) });
  }

  const { totalWords } = mushaf;
  const percent = totalWords === 0 ? 0 : Math.round((memorizedWords * 1000) / totalWords) / 10;
  return { memorizedWords, totalWords, percent, pages, surahs };
}
