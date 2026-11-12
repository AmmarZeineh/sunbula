import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import type { MushafDataset } from 'quran-data/src/model';
import { MushafIndex } from '../domain/mushaf-index';

/**
 * The dataset in the quran-data package. Both files are named in static require.resolve calls
 * so that file tracers (Vercel's serverless packaging) ship the dataset and its checksum.
 */
export function defaultDatasetPath(): string {
  require.resolve('quran-data/dist/mushaf-v1.json.sha256');
  return require.resolve('quran-data/dist/mushaf-v1.json');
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
