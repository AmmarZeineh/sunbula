import type { AyahRange, MushafIndex } from '../../quran';

export type PaperHistoryKind = 'JUZ' | 'SURAH';

/** A whole juz or surah memorized before the app. */
export interface PaperHistoryItem {
  kind: PaperHistoryKind;
  number: number;
}

/** The ayahs the item covers; 400 INVALID_JUZ or INVALID_SURAH when it does not exist. */
export function rangeOfItem(mushaf: MushafIndex, item: PaperHistoryItem): AyahRange {
  return item.kind === 'JUZ' ? mushaf.juzRange(item.number) : mushaf.surahRange(item.number);
}

export function sameItem(a: PaperHistoryItem, b: PaperHistoryItem): boolean {
  return a.kind === b.kind && a.number === b.number;
}

/**
 * Checks every item against the mushaf (INVALID_JUZ / INVALID_SURAH) and drops repeats, so the
 * same juz or surah sent twice in one request is recorded once. Keeps first-seen order.
 */
export function parsePaperHistoryItems(
  mushaf: MushafIndex,
  raw: readonly PaperHistoryItem[],
): PaperHistoryItem[] {
  const items: PaperHistoryItem[] = [];
  for (const item of raw) {
    rangeOfItem(mushaf, item);
    if (!items.some((seen) => sameItem(seen, item))) {
      items.push({ kind: item.kind, number: item.number });
    }
  }
  return items;
}
