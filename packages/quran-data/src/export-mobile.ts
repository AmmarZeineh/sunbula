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
import {
  mapQulWords,
  parseQulWordsJson,
  readQulLayout,
  readQulWords,
  type QulAyahEnd,
  type QulLayoutLine,
} from './adapters/qul';
import { parseTanzilMetadata } from './adapters/tanzil';
import { SOURCES } from './build';
import { CANONICAL_AYAH_COUNTS, PAGE_COUNT } from './canonical-counts';
import { DIACRITIC_EXCEPTIONS } from './diacritic-exceptions';
import type { MushafDataset } from './model';
import { validate } from './validate';

export type MobileLineType = 'ayah' | 'surah_name' | 'basmallah';

/** `[surah, ayah, wordIndex, glyph, text]`: an array, to keep the bundled file small. */
export type MobileWord = [number, number, number, string, string];

/**
 * `[surah, ayah, glyph, after]`: an ayah-end marker and how many of its line's words come before
 * it. It follows the ayah's last word, or opens the line (`after` 0) when the print carries it
 * over.
 */
export type MobileAyahEnd = [number, number, string, number];

export interface MobileLine {
  line: number;
  type: MobileLineType;
  centered: boolean;
  /** Only on `surah_name` lines: the surah that starts there. */
  surah?: number;
  /** Empty on `surah_name` and `basmallah` lines, never empty on `ayah` lines. */
  words: MobileWord[];
  /** Only on `ayah` lines that hold an ayah-end marker, in line order. */
  ends?: MobileAyahEnd[];
}

export interface MobilePage {
  page: number;
  lines: MobileLine[];
}

export interface MobileMushaf {
  version: MushafDataset['version'];
  /** `startPage`: the page of the surah's first ayah (its name line may end the page before). */
  surahs: { number: number; nameAr: string; ayahCount: number; startPage: number }[];
  /** The first ayah of each juz, in order (juz 1 opens at 1:1). */
  juz: { juz: number; surah: number; ayah: number }[];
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
  ayahEnds?: readonly QulAyahEnd[],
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
  if (ayahEnds) placeAyahEnds(ds, ayahEnds, lineAt, issues);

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

  const juz = juzStarts(ds, issues);

  if (issues.length > 0) {
    throw new Error(`Mobile export failed:\n  ${issues.join('\n  ')}`);
  }
  return {
    version: ds.version,
    surahs,
    juz,
    ayahs,
    pages: [...pages.values()].sort((a, b) => a.page - b.page),
  };
}

/**
 * The first ayah of each juz, from the juz the verified dataset gives every ayah (checked there
 * against the Tanzil metadata). Juz run 1, 2, … in mushaf order without a gap or a return.
 */
function juzStarts(ds: MushafDataset, issues: string[]): MobileMushaf['juz'] {
  const starts: MobileMushaf['juz'] = [];
  for (const a of ds.ayahs) {
    const last = starts.at(-1);
    if (last?.juz === a.juz) continue;
    if (a.juz !== (last?.juz ?? 0) + 1) {
      issues.push(`ayah ${a.surah}:${a.ayah} is in juz ${a.juz} after juz ${last?.juz ?? 'none'}`);
      continue;
    }
    starts.push({ juz: a.juz, surah: a.surah, ayah: a.ayah });
  }
  return starts;
}

/**
 * Puts each ayah-end marker on its line, after the line's words that come before it. Each ayah
 * has exactly one, with a glyph, right after its last word: on that word's line, or opening the
 * next line of the same page or the first line of the next page.
 */
function placeAyahEnds(
  ds: MushafDataset,
  ayahEnds: readonly QulAyahEnd[],
  lineAt: Map<string, MobileLine>,
  issues: string[],
): void {
  const lastWord = new Map<string, { page: number; line: number }>();
  for (const w of ds.words) lastWord.set(`${w.surah}:${w.ayah}`, { page: w.page, line: w.line });
  const seen = new Set<string>();
  for (const e of ayahEnds) {
    const ref = `${e.surah}:${e.ayah}`;
    const where = `${e.page}/${e.line}`;
    const line = lineAt.get(where);
    const last = lastWord.get(ref);
    if (seen.has(ref)) {
      issues.push(`ayah ${ref} has two ayah-end markers`);
      continue;
    }
    seen.add(ref);
    if (e.glyph === undefined) {
      issues.push(`the ayah-end marker of ${ref} has no glyph`);
    } else if (!line || line.type !== 'ayah') {
      issues.push(`the ayah-end marker of ${ref} is on line ${where}, which is not an ayah line`);
    } else if (!last) {
      issues.push(`the ayah-end marker of ${ref} has no ayah`);
    } else {
      const sameLine = last.page === e.page && last.line === e.line;
      const after = line.words.filter(
        ([s, a]) => s < e.surah || (s === e.surah && a <= e.ayah),
      ).length;
      if (!sameLine && after !== 0) {
        issues.push(`the ayah-end marker of ${ref} is apart from its ayah on line ${where}`);
      }
      if (!sameLine && !followsLine(last, e, lineAt)) {
        issues.push(`the ayah-end marker of ${ref} is not on the line after its last word`);
      }
      (line.ends ??= []).push([e.surah, e.ayah, e.glyph, after]);
    }
  }
  for (const a of ds.ayahs) {
    if (!seen.has(`${a.surah}:${a.ayah}`))
      issues.push(`ayah ${a.surah}:${a.ayah} has no ayah-end marker`);
  }
}

/** Whether [next] is the line right after [prev]: same page, or the next page's first line. */
function followsLine(
  prev: { page: number; line: number },
  next: { page: number; line: number },
  lineAt: Map<string, MobileLine>,
): boolean {
  if (next.page === prev.page) return next.line === prev.line + 1;
  return (
    next.page === prev.page + 1 && next.line === 1 && !lineAt.has(`${prev.page}/${prev.line + 1}`)
  );
}

/** Deterministic JSON: fixed key order, one surah, ayah or page per line. */
export function serializeMobile(m: MobileMushaf): string {
  const line = (l: MobileLine) => ({
    line: l.line,
    type: l.type,
    centered: l.centered,
    ...(l.surah === undefined ? {} : { surah: l.surah }),
    words: l.words,
    ...(l.ends === undefined || l.ends.length === 0 ? {} : { ends: l.ends }),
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
    ['juz', m.juz.map((j) => ({ juz: j.juz, surah: j.surah, ayah: j.ayah }))],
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
  const required = [
    DATASET,
    `${DATASET}.sha256`,
    SOURCES.qulLayout,
    SOURCES.qulText,
    SOURCES.qulGlyphs,
    SOURCES.tanzilMetadata,
  ];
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

  // The ayah-end markers, which the verified dataset leaves out, from the same QUL sources (the
  // mapping checks each marker's number against its ayah).
  const layout = readQulLayout(SOURCES.qulLayout);
  const { ayahEnds } = mapQulWords(
    layout,
    readQulWords(SOURCES.qulText),
    parseQulWordsJson(readFileSync(SOURCES.qulGlyphs, 'utf8')),
  );
  const out = serializeMobile(buildMobileExport(ds, layout, MADANI_COUNTS, ayahEnds));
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
