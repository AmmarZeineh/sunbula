import { mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { loadMushafIndex } from './dataset.loader';

describe('loadMushafIndex', () => {
  it('loads the real dataset with 6236 ayahs', () => {
    expect(loadMushafIndex().globalIndex({ surah: 114, ayah: 6 })).toBe(6236);
  });

  it('throws on checksum mismatch', () => {
    const dir = mkdtempSync(join(tmpdir(), 'mushaf-'));
    const json = join(dir, 'mushaf-v1.json');
    writeFileSync(json, '{"version":"madani-hafs-v1"}');
    writeFileSync(`${json}.sha256`, `${'0'.repeat(64)}  mushaf-v1.json\n`);
    expect(() => loadMushafIndex(json)).toThrow(/checksum/i);
  });
});
