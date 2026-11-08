import type { MistakeType } from '../../../shared/domain/labels.ar';
import type { AyahRange, MushafIndex } from '../../quran';
import { duplicateMistake, mistakeOutsideRange, tooManyMistakes } from './errors';

/** How many mistakes one recitation may carry. */
export const MAX_MISTAKES = 500;

/**
 * A mistake on one word of the recitation, stored as a mushaf reference (surah, ayah, 1-based
 * word position in the ayah), never as word text. A word carries at most one mistake.
 */
export interface Mistake {
  surah: number;
  ayah: number;
  word: number;
  type: MistakeType;
}

/** Mushaf order: by surah, then ayah, then word. */
function compareMistakes(a: Mistake, b: Mistake): number {
  return a.surah - b.surah || a.ayah - b.ayah || a.word - b.word;
}

function sameWord(a: Mistake, b: Mistake): boolean {
  return compareMistakes(a, b) === 0;
}

/**
 * Validates the mistakes against the (already validated) range and returns copies in mushaf
 * order: 400 TOO_MANY_MISTAKES, INVALID_AYAH / INVALID_WORD for a word the mushaf does not
 * have, MISTAKE_OUTSIDE_RANGE, DUPLICATE_MISTAKE (two mistakes on one word, whatever their type).
 */
export function parseMistakes(
  mushaf: MushafIndex,
  range: AyahRange,
  mistakes: readonly Mistake[],
): Mistake[] {
  if (mistakes.length > MAX_MISTAKES) throw tooManyMistakes(MAX_MISTAKES);
  for (const mistake of mistakes) {
    mushaf.assertWord(mistake);
    if (!mushaf.inRange(mistake, range)) throw mistakeOutsideRange();
  }
  const sorted = mistakes
    .map(({ surah, ayah, word, type }) => ({ surah, ayah, word, type }))
    .sort(compareMistakes);
  sorted.forEach((mistake, i) => {
    const previous = sorted[i - 1];
    if (previous !== undefined && sameWord(previous, mistake)) throw duplicateMistake();
  });
  return sorted;
}

/** Equal lists of mistakes in mushaf order (as parseMistakes returns them). */
export function sameMistakes(a: readonly Mistake[], b: readonly Mistake[]): boolean {
  return (
    a.length === b.length &&
    a.every((mistake, i) => {
      const other = b[i];
      return other !== undefined && sameWord(mistake, other) && mistake.type === other.type;
    })
  );
}
