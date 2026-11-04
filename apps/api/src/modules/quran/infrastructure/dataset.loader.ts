import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import type { MushafDataset } from 'quran-data/src/model';
import { MushafIndex } from '../domain/mushaf-index';

export function defaultDatasetPath(): string {
  return join(dirname(require.resolve('quran-data/package.json')), 'dist', 'mushaf-v1.json');
}

/** Reads the dataset once, verifies its sha256 sidecar (throws on mismatch) and builds the index. */
export function loadMushafIndex(datasetPath: string = defaultDatasetPath()): MushafIndex {
  const bytes = readFileSync(datasetPath);
  const expected = readFileSync(`${datasetPath}.sha256`, 'utf8').trim().split(/\s+/)[0];
  const actual = createHash('sha256').update(bytes).digest('hex');
  if (actual !== expected) {
    throw new Error(
      `Mushaf dataset checksum mismatch for ${datasetPath}: expected ${expected}, got ${actual}`,
    );
  }
  return new MushafIndex(JSON.parse(bytes.toString('utf8')) as MushafDataset);
}
