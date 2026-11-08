/** Canonical Madani (Hafs) mushaf dataset produced by `build.ts` and consumed by the API and apps. */
export interface MushafDataset {
  version: 'madani-hafs-v1';
  surahs: MushafSurah[]; // 114
  ayahs: MushafAyah[]; // 6236
  words: MushafWord[]; // mushaf order; ayah-end markers excluded
  pages: MushafPage[]; // 604
}

export interface MushafSurah {
  number: number;
  nameAr: string;
  ayahCount: number;
}

export interface MushafAyah {
  surah: number;
  ayah: number;
  /** 1-based position of the ayah in the whole mushaf (1..6236). */
  globalIndex: number;
  juz: number;
  /** Tanzil Uthmani text, verbatim. */
  textUthmani: string;
  wordCount: number;
}

export interface MushafWord {
  surah: number;
  ayah: number;
  /** 1-based position of the word inside its ayah. */
  wordIndex: number;
  page: number;
  line: number;
  text: string;
  glyph?: string;
}

export interface MushafPage {
  page: number;
  lineCount: number;
}
