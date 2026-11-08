import { MushafIndex } from '../../src/modules/quran';
import { loadMushafIndex } from '../../src/modules/quran/infrastructure/dataset.loader';

let shared: MushafIndex | undefined;

/** Loads the real dataset once per test process. */
export function sharedMushafIndex(): MushafIndex {
  shared ??= loadMushafIndex();
  return shared;
}
