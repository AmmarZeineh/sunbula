import type { MushafIndex } from '../../quran';
import type { Recitation } from '../domain/recitation';

/** A recitation as the API shows it: with the mushaf pages its range touches. */
export interface RecitationView {
  recitation: Recitation;
  /** Ascending and distinct (MushafIndex.pagesOf). */
  pages: number[];
}

export function viewOf(mushaf: MushafIndex, recitation: Recitation): RecitationView {
  return { recitation, pages: mushaf.pagesOf(recitation.range) };
}
