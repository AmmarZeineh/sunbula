import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { parseTanzilMetadata, parseTanzilText } from '../src/adapters/tanzil';
import { CANONICAL_AYAH_COUNTS } from '../src/canonical-counts';

describe('CANONICAL_AYAH_COUNTS', () => {
  it('has 114 surahs summing to 6236 ayahs', () => {
    expect(CANONICAL_AYAH_COUNTS).toHaveLength(114);
    expect(CANONICAL_AYAH_COUNTS.reduce((a, b) => a + b, 0)).toBe(6236);
  });

  it('has the well-known counts of a few surahs', () => {
    expect(CANONICAL_AYAH_COUNTS[0]).toBe(7);
    expect(CANONICAL_AYAH_COUNTS[1]).toBe(286);
    expect(CANONICAL_AYAH_COUNTS[25]).toBe(227);
    expect(CANONICAL_AYAH_COUNTS[102]).toBe(3);
    expect(CANONICAL_AYAH_COUNTS[113]).toBe(6);
  });
});

const sources = join(__dirname, '..', 'sources', 'tanzil');
const metadataPath = join(sources, 'quran-data.xml');
const textPath = join(sources, 'quran-uthmani.xml');
const describeIf = (condition: boolean) => (condition ? describe : describe.skip);

describeIf(existsSync(metadataPath) && existsSync(textPath))('agrees with Tanzil', () => {
  it('matches the ayah counts in Tanzil metadata', () => {
    const meta = parseTanzilMetadata(readFileSync(metadataPath, 'utf8'));
    expect(meta.suras.map((s) => s.ayahCount)).toEqual(CANONICAL_AYAH_COUNTS);
  });

  it('matches the number of ayahs present in the Tanzil Uthmani text', () => {
    const ayahs = parseTanzilText(readFileSync(textPath, 'utf8')).ayahs;
    const perSurah = Array.from({ length: 114 }, () => 0);
    for (const a of ayahs) perSurah[a.surah - 1] = (perSurah[a.surah - 1] ?? 0) + 1;
    expect(perSurah).toEqual(CANONICAL_AYAH_COUNTS);
  });
});
