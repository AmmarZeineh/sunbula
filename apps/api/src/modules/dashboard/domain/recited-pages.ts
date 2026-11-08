import type { AyahRange, MushafIndex } from '../../quran';

/** The number of distinct (student, page) pairs the recitations touch. */
export function countRecitedPages(
  recitations: readonly { studentId: string; range: AyahRange }[],
  mushaf: MushafIndex,
): number {
  const pairs = new Set<string>();
  for (const { studentId, range } of recitations) {
    for (const page of mushaf.pagesOf(range)) pairs.add(`${studentId}:${page}`);
  }
  return pairs.size;
}
