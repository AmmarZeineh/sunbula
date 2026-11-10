import type { QulMapped } from '../src/adapters/qul';
import type { TanzilMetadata, TanzilText } from '../src/adapters/tanzil';
import { mergeSources, serialize } from '../src/build';
import { validate } from '../src/validate';
import { FIXTURE_COUNTS, fixture } from './fixtures/dataset';

const text: TanzilText = {
  notice: '',
  ayahs: fixture.ayahs.map((a) => ({ surah: a.surah, ayah: a.ayah, text: a.textUthmani })),
};
const meta: TanzilMetadata = {
  suras: fixture.surahs.map((s) => ({ ...s })),
  juzStarts: [
    { juz: 2, surah: 2, ayah: 1 },
    { juz: 1, surah: 1, ayah: 1 },
  ],
  pageStarts: [],
};
const qul: QulMapped = { words: fixture.words, pages: fixture.pages, ayahEnds: [] };

describe('mergeSources', () => {
  it('takes ayah text from Tanzil, words from QUL, and derives juz and word counts', () => {
    expect(mergeSources(text, meta, qul)).toEqual(fixture);
  });

  it('produces a dataset that validates', () => {
    expect(validate(mergeSources(text, meta, qul), { counts: FIXTURE_COUNTS })).toEqual([]);
  });
});

describe('serialize', () => {
  it('round-trips to the same dataset', () => {
    expect(JSON.parse(serialize(fixture))).toEqual(fixture);
  });

  it('is independent of the key order of its input', () => {
    const shuffled = structuredClone(fixture);
    shuffled.words = shuffled.words.map(({ text: t, line, page, wordIndex, ayah, surah }) => ({
      text: t,
      line,
      page,
      wordIndex,
      ayah,
      surah,
    }));
    expect(serialize(shuffled)).toBe(serialize(fixture));
  });

  it('writes one array element per line and omits absent glyphs', () => {
    const out = serialize(fixture);
    expect(out.split('\n')).toContain(
      '{"surah":1,"ayah":1,"wordIndex":1,"page":1,"line":2,"text":"قَالَ"},',
    );
    expect(out).not.toContain('glyph');
  });
});
