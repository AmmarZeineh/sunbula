/**
 * CLI: dist/mushaf-v1.json (the verified build) + the QUL layout → dist/mushaf-pages-v1.json, the
 * page-by-page data bundled in the mobile app (+ .sha256).
 *
 * Word text, glyphs and placement are copied verbatim from the verified dataset, which is checked
 * against its sha256 and validated again before use; the layout only adds what the build drops:
 * the type and centering of every line, and the surah of each surah-name line. Nothing is written
 * when any check fails.
 */
import { createHash } from 'node:crypto';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { readQulLayout, type QulLayoutLine } from './adapters/qul';
import { parseTanzilMetadata } from './adapters/tanzil';
import { SOURCES } from './build';
import { CANONICAL_AYAH_COUNTS, PAGE_COUNT } from './canonical-counts';
import { DIACRITIC_EXCEPTIONS } from './diacritic-exceptions';
import type { MushafDataset } from './model';
import { validate } from './validate';

export type MobileLineType = 'ayah' | 'surah_name' | 'basmallah';

/** `[surah, ayah, wordIndex, glyph, text]`: an array, to keep the bundled file small. */
export type MobileWord = [number, number, number, string, string];

export interface MobileLine {
  line: number;
  type: MobileLineType;
  centered: boolean;
  /** Only on `surah_name` lines: the surah that starts there. */
  surah?: number;
  /** Empty on `surah_name` and `basmallah` lines, never empty on `ayah` lines. */
  words: MobileWord[];
}

export interface MobilePage {
  page: number;
  lines: MobileLine[];
}

export interface MobileMushaf {
  version: MushafDataset['version'];
  /** `startPage`: the page of the surah's first ayah (its name line may end the page before). */
  surahs: { number: number; nameAr: string; ayahCount: number; startPage: number }[];
  /** `page`: the page of the ayah's first word. */
  ayahs: { surah: number; ayah: number; page: number }[];
  pages: MobilePage[];
}

export interface ExpectedCounts {
  pages: number;
  surahs: number;
  ayahs: number;
  words: number;
}

/** The Madani mushaf (Hafs): ayah-end markers are not words. */
export const MADANI_COUNTS: ExpectedCounts = Object.freeze({
  pages: PAGE_COUNT,
  surahs: 114,
  ayahs: 6236,
  words: 77432,
});

const LINE_TYPES: readonly string[] = ['ayah', 'surah_name', 'basmallah'];
const isLineType = (t: string): t is MobileLineType => LINE_TYPES.includes(t);

/**
 * Lays the verified dataset out line by line. Throws, listing every problem, when the counts
 * differ from [expected] or the dataset and the layout disagree.
 */
export function buildMobileExport(
  ds: MushafDataset,
  layout: readonly QulLayoutLine[],
  expected: ExpectedCounts = MADANI_COUNTS,
): MobileMushaf {
  const issues: string[] = [];
  const count = (what: keyof ExpectedCounts, actual: number) => {
    if (actual !== expected[what]) issues.push(`${actual} ${what}, expected ${expected[what]}`);
  };
  count('pages', ds.pages.length);
  count('surahs', ds.surahs.length);
  count('ayahs', ds.ayahs.length);
  count('words', ds.words.length);

  const pages = new Map<number, MobilePage>();
  const lineAt = new Map<string, MobileLine>();
  for (const l of layout) {
    if (!isLineType(l.lineType)) {
      issues.push(`unknown line type "${l.lineType}" on line ${l.pageNumber}/${l.lineNumber}`);
      continue;
    }
    const page = pages.get(l.pageNumber) ?? { page: l.pageNumber, lines: [] };
    pages.set(l.pageNumber, page);
    const line: MobileLine = {
      line: l.lineNumber,
      type: l.lineType,
      centered: l.isCentered,
      ...(l.lineType === 'surah_name' && l.surahNumber !== null ? { surah: l.surahNumber } : {}),
      words: [],
    };
    page.lines.push(line);
    lineAt.set(`${l.pageNumber}/${l.lineNumber}`, line);
  }

  const layoutPages = [...pages.keys()].sort((a, b) => a - b);
  const datasetPages = ds.pages.map((p) => p.page);
  if (layoutPages.join() !== datasetPages.join()) {
    issues.push('the layout and the dataset have different pages');
  }
  for (const p of ds.pages) {
    const numbers = pages.get(p.page)?.lines.map((l) => l.line) ?? [];
    const inOrder = numbers.every((n, i) => n === i + 1);
    if (!inOrder || numbers.length !== p.lineCount) {
      issues.push(`page ${p.page} has lines ${numbers.join(',')}, expected 1..${p.lineCount}`);
    }
  }

  const ayahPage = new Map<string, number>();
  for (const w of ds.words) {
    const where = `${w.page}/${w.line}`;
    const line = lineAt.get(where);
    const ref = `${w.surah}:${w.ayah}:${w.wordIndex}`;
    if (w.glyph === undefined) {
      issues.push(`word ${ref} has no glyph`);
    } else if (!line) {
      issues.push(`word ${ref} is on line ${where}, which the layout lacks`);
    } else if (line.type !== 'ayah') {
      issues.push(`word ${ref} is on ${line.type} line ${where}`);
    } else {
      line.words.push([w.surah, w.ayah, w.wordIndex, w.glyph, w.text]);
    }
    if (w.wordIndex === 1) ayahPage.set(`${w.surah}:${w.ayah}`, w.page);
  }
  for (const [where, line] of lineAt) {
    if (line.type === 'ayah' && line.words.length === 0) {
      issues.push(`ayah line ${where} has no words`);
    }
  }

  const headerPage = new Map<number, number>();
  for (const l of layout) {
    if (l.lineType === 'surah_name' && l.surahNumber !== null) {
      if (headerPage.has(l.surahNumber)) issues.push(`surah ${l.surahNumber} has two name lines`);
      headerPage.set(l.surahNumber, l.pageNumber);
    }
  }
  // In this print a surah's name line may close the page before its first ayah (e.g. 80).
  const surahs = ds.surahs.map((s) => {
    const startPage = ayahPage.get(`${s.number}:1`) ?? 0;
    const header = headerPage.get(s.number);
    if (header === undefined || (header !== startPage && header !== startPage - 1)) {
      issues.push(`surah ${s.number} has no surah_name line on or just before page ${startPage}`);
    }
    return { number: s.number, nameAr: s.nameAr, ayahCount: s.ayahCount, startPage };
  });
  const ayahs = ds.ayahs.map((a) => {
    const page = ayahPage.get(`${a.surah}:${a.ayah}`) ?? 0;
    if (page === 0) issues.push(`ayah ${a.surah}:${a.ayah} has no first word`);
    return { surah: a.surah, ayah: a.ayah, page };
  });

  if (issues.length > 0) {
    throw new Error(`Mobile export failed:\n  ${issues.join('\n  ')}`);
  }
  return {
    version: ds.version,
    surahs,
    ayahs,
    pages: [...pages.values()].sort((a, b) => a.page - b.page),
  };
}

/** Deterministic JSON: fixed key order, one surah, ayah or page per line. */
export function serializeMobile(m: MobileMushaf): string {
  const line = (l: MobileLine) => ({
    line: l.line,
    type: l.type,
    centered: l.centered,
    ...(l.surah === undefined ? {} : { surah: l.surah }),
    words: l.words,
  });
  const sections: [string, unknown[]][] = [
    [
      'surahs',
      m.surahs.map((s) => ({
        number: s.number,
        nameAr: s.nameAr,
        ayahCount: s.ayahCount,
        startPage: s.startPage,
      })),
    ],
    ['ayahs', m.ayahs.map((a) => ({ surah: a.surah, ayah: a.ayah, page: a.page }))],
    ['pages', m.pages.map((p) => ({ page: p.page, lines: p.lines.map(line) }))],
  ];
  const body = sections.map(
    ([name, items]) =>
      `${JSON.stringify(name)}:[\n${items.map((item) => JSON.stringify(item)).join(',\n')}\n]`,
  );
  return `{${JSON.stringify('version')}:${JSON.stringify(m.version)},\n${body.join(',\n')}\n}\n`;
}

const DIST = join(__dirname, '..', 'dist');
const DATASET = join(DIST, 'mushaf-v1.json');
const OUT = join(DIST, 'mushaf-pages-v1.json');

const sha256 = (text: string) => createHash('sha256').update(text, 'utf8').digest('hex');

function main(): number {
  const required = [DATASET, `${DATASET}.sha256`, SOURCES.qulLayout, SOURCES.tanzilMetadata];
  const missing = required.filter((p) => !existsSync(p));
  if (missing.length > 0) {
    console.error('Missing files (run the build first; see packages/quran-data/README.md):');
    for (const p of missing) console.error(`  ${p}`);
    return 1;
  }

  const json = readFileSync(DATASET, 'utf8');
  if (readFileSync(`${DATASET}.sha256`, 'utf8') !== `${sha256(json)}  mushaf-v1.json\n`) {
    console.error(`${DATASET} does not match its sha256 file; rebuild it.`);
    return 1;
  }
  const ds = JSON.parse(json) as MushafDataset;
  const meta = parseTanzilMetadata(readFileSync(SOURCES.tanzilMetadata, 'utf8'));
  const issues = validate(ds, {
    counts: CANONICAL_AYAH_COUNTS,
    pageCount: PAGE_COUNT,
    juzStarts: meta.juzStarts,
    pageStarts: meta.pageStarts,
    diacriticExceptions: DIACRITIC_EXCEPTIONS,
  });
  if (issues.length > 0) {
    for (const issue of issues) console.error(`${issue.code} ${issue.message}`);
    console.error(`FAILED with ${issues.length} issue(s); nothing written.`);
    return 1;
  }

  const out = serializeMobile(buildMobileExport(ds, readQulLayout(SOURCES.qulLayout)));
  writeFileSync(OUT, out, 'utf8');
  writeFileSync(`${OUT}.sha256`, `${sha256(out)}  mushaf-pages-v1.json\n`, 'utf8');
  const { pages, ayahs, words } = MADANI_COUNTS;
  console.log(`OK ${pages} pages, ${ayahs} ayahs, ${words} words → ${OUT}`);
  return 0;
}

if (require.main === module) {
  try {
    process.exitCode = main();
  } catch (error) {
    console.error(error instanceof Error ? error.message : error);
    process.exitCode = 1;
  }
}
