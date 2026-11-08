import { existsSync, readFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { join } from 'node:path';
import { readQulLayout, type QulLayoutLine } from '../src/adapters/qul';
import {
  buildMobileExport,
  serializeMobile,
  type ExpectedCounts,
  type MobileMushaf,
} from '../src/export-mobile';
import type { MushafDataset } from '../src/model';
import { fixture } from './fixtures/dataset';

const line = (
  pageNumber: number,
  lineNumber: number,
  lineType: string,
  surahNumber: number | null = null,
  isCentered = false,
): QulLayoutLine => ({
  pageNumber,
  lineNumber,
  lineType,
  isCentered,
  // The export takes word placement from the verified dataset, not from these ranges.
  firstWordId: null,
  lastWordId: null,
  surahNumber,
});

/** Layout of the fixture: pages 1 and 3 open a surah; page 2 is two ayah lines. */
const layout: QulLayoutLine[] = [
  line(1, 1, 'surah_name', 1, true),
  line(1, 2, 'ayah'),
  line(1, 3, 'ayah', null, true),
  line(2, 1, 'ayah'),
  line(2, 2, 'ayah'),
  line(3, 1, 'surah_name', 2, true),
  line(3, 2, 'ayah'),
  line(3, 3, 'ayah'),
];

const glyph = (i: number) => String.fromCodePoint(0xfb51 + i);
const withGlyphs = (ds: MushafDataset): MushafDataset => ({
  ...ds,
  words: ds.words.map((w, i) => ({ ...w, glyph: glyph(i) })),
});

const dataset = withGlyphs(fixture);
const counts: ExpectedCounts = { pages: 3, surahs: 2, ayahs: 5, words: 13 };

describe('buildMobileExport', () => {
  const out = buildMobileExport(dataset, layout, counts);

  it('lays every page out as its layout lines, with the words of each ayah line', () => {
    expect(out.pages.map((p) => p.page)).toEqual([1, 2, 3]);
    expect(out.pages[0]?.lines).toEqual([
      { line: 1, type: 'surah_name', centered: true, surah: 1, words: [] },
      {
        line: 2,
        type: 'ayah',
        centered: false,
        words: [
          [1, 1, 1, glyph(0), 'قَالَ'],
          [1, 1, 2, glyph(1), 'ٱلۡمُعَلِّمُ'],
          [1, 1, 3, glyph(2), 'دَرۡسٗا'],
        ],
      },
      {
        line: 3,
        type: 'ayah',
        centered: true,
        words: [
          [1, 2, 1, glyph(3), 'كَتَبَ'],
          [1, 2, 2, glyph(4), 'ٱلطَّالِبُ'],
        ],
      },
    ]);
  });

  it('copies the text and glyph of every word verbatim, in mushaf order', () => {
    const words = out.pages.flatMap((p) => p.lines.flatMap((l) => l.words));
    expect(words).toEqual(
      dataset.words.map((w) => [w.surah, w.ayah, w.wordIndex, w.glyph, w.text]),
    );
  });

  it('gives each surah its start page and each ayah the page of its first word', () => {
    expect(out.surahs).toEqual([
      { number: 1, nameAr: 'الأولى', ayahCount: 3, startPage: 1 },
      { number: 2, nameAr: 'الثانية', ayahCount: 2, startPage: 3 },
    ]);
    expect(out.ayahs).toEqual([
      { surah: 1, ayah: 1, page: 1 },
      { surah: 1, ayah: 2, page: 1 },
      { surah: 1, ayah: 3, page: 2 },
      { surah: 2, ayah: 1, page: 3 },
      { surah: 2, ayah: 2, page: 3 },
    ]);
  });

  it('fails when a count differs from the expected one', () => {
    expect(() => buildMobileExport(dataset, layout, { ...counts, words: 14 })).toThrow(
      /13 words, expected 14/,
    );
    expect(() => buildMobileExport(dataset, layout, { ...counts, pages: 604 })).toThrow(
      /3 pages, expected 604/,
    );
  });

  it('fails when a word lacks its glyph', () => {
    const noGlyph = structuredClone(dataset);
    delete noGlyph.words[4]?.glyph;
    expect(() => buildMobileExport(noGlyph, layout, counts)).toThrow(/glyph/);
  });

  it('fails when a word sits on a line that is not an ayah line', () => {
    const moved = structuredClone(dataset);
    const first = moved.words[0];
    if (first) first.line = 1;
    expect(() => buildMobileExport(moved, layout, counts)).toThrow(/surah_name line 1\/1/);
  });

  it('fails when an ayah line has no words', () => {
    const extra = [...layout.slice(0, 5), line(2, 3, 'ayah'), ...layout.slice(5)];
    const ds = structuredClone(dataset);
    const page2 = ds.pages.find((p) => p.page === 2);
    if (page2) page2.lineCount = 3;
    expect(() => buildMobileExport(ds, extra, counts)).toThrow(/ayah line 2\/3 has no words/);
  });

  it('fails when the lines of a page are not numbered 1..n', () => {
    const gap = layout.map((l) =>
      l.pageNumber === 2 && l.lineNumber === 2 ? { ...l, lineNumber: 3 } : l,
    );
    expect(() => buildMobileExport(dataset, gap, counts)).toThrow(/page 2/);
  });

  it('accepts a surah name line that ends the page before the first ayah', () => {
    const early = [
      ...layout.slice(0, 5),
      line(2, 3, 'surah_name', 2, true),
      line(3, 1, 'basmallah', null, true),
      ...layout.slice(6),
    ];
    const ds = structuredClone(dataset);
    const page2 = ds.pages.find((p) => p.page === 2);
    if (page2) page2.lineCount = 3;
    const out = buildMobileExport(ds, early, counts);
    expect(out.surahs[1]?.startPage).toBe(3);
    expect(out.pages[1]?.lines[2]).toEqual({
      line: 3,
      type: 'surah_name',
      centered: true,
      surah: 2,
      words: [],
    });
  });

  it('fails when a surah has no name line on or just before its first page', () => {
    const noHeader = layout.map((l) =>
      l.pageNumber === 3 && l.lineNumber === 1
        ? { ...l, lineType: 'basmallah', surahNumber: null }
        : l,
    );
    expect(() => buildMobileExport(dataset, noHeader, counts)).toThrow(
      /surah 2 has no surah_name line on or just before page 3/,
    );
  });
});

describe('serializeMobile', () => {
  const out = buildMobileExport(dataset, layout, counts);

  it('round-trips and writes one page, ayah and surah per line', () => {
    const json = serializeMobile(out);
    expect(JSON.parse(json)).toEqual(out);
    expect(json.split('\n')).toContain('{"surah":1,"ayah":3,"page":2},');
    expect(json.split('\n').filter((l) => l.startsWith('{"page":'))).toHaveLength(3);
    expect(json.endsWith('\n')).toBe(true);
  });

  it('omits surah on lines that carry none', () => {
    expect(serializeMobile(out)).toContain('{"line":2,"type":"ayah","centered":false,"words"');
  });
});

const ROOT = join(__dirname, '..');
const exportPath = join(ROOT, 'dist', 'mushaf-pages-v1.json');
const describeIf = (condition: boolean) => (condition ? describe : describe.skip);

describeIf(existsSync(exportPath))('real mobile export (dist/mushaf-pages-v1.json)', () => {
  const json = existsSync(exportPath) ? readFileSync(exportPath, 'utf8') : '{}';
  const real = JSON.parse(json) as MobileMushaf;

  it("export has 604 pages, 6236 ayahs, 77432 words, every page's lines in order, every ayah line non-empty", () => {
    expect(real.pages).toHaveLength(604);
    expect(real.surahs).toHaveLength(114);
    expect(real.ayahs).toHaveLength(6236);
    const lines = real.pages.flatMap((p) => p.lines);
    expect(lines.reduce((n, l) => n + l.words.length, 0)).toBe(77432);
    for (const [i, page] of real.pages.entries()) {
      expect(page.page).toBe(i + 1);
      expect(page.lines.map((l) => l.line)).toEqual(page.lines.map((_, j) => j + 1));
    }
    for (const l of lines) {
      expect(l.words.length > 0).toBe(l.type === 'ayah');
    }
  });

  it('page 1 is 8 lines opening with the surah name of Al-Fatiha', () => {
    const page1 = real.pages[0];
    expect(page1?.lines).toHaveLength(8);
    expect(page1?.lines[0]).toMatchObject({ type: 'surah_name', surah: 1 });
  });

  it('matches its sha256 file', () => {
    const sha = createHash('sha256').update(json, 'utf8').digest('hex');
    expect(readFileSync(`${exportPath}.sha256`, 'utf8')).toBe(`${sha}  mushaf-pages-v1.json\n`);
  });

  const datasetPath = join(ROOT, 'dist', 'mushaf-v1.json');
  const layoutPath = join(ROOT, 'sources', 'qul', 'mushaf-layout-v1.db');
  describeIf(existsSync(datasetPath) && existsSync(layoutPath))('against its sources', () => {
    it('is what the verified dataset and the QUL layout give today', () => {
      const ds = JSON.parse(readFileSync(datasetPath, 'utf8')) as MushafDataset;
      expect(serializeMobile(buildMobileExport(ds, readQulLayout(layoutPath)))).toBe(json);
    });
  });
});
