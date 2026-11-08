/**
 * CLI: sources/ → dist/mushaf-v1.json (+ .sha256 and the Tanzil notice).
 * Tanzil gives ayah text and metadata; QUL gives words with page/line (and optional glyphs).
 * Exits with code 1 and prints every issue when a source is missing or validation fails.
 */
import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import {
  mapQulWords,
  parseQulWordsJson,
  readQulLayout,
  readQulWords,
  type QulMapped,
} from './adapters/qul';
import {
  parseTanzilMetadata,
  parseTanzilText,
  type TanzilMetadata,
  type TanzilText,
} from './adapters/tanzil';
import { CANONICAL_AYAH_COUNTS, PAGE_COUNT } from './canonical-counts';
import { DIACRITIC_EXCEPTIONS } from './diacritic-exceptions';
import { renderHafizReview } from './hafiz-review';
import type { MushafDataset, MushafWord } from './model';
import { validate } from './validate';

const ROOT = join(__dirname, '..');
export const SOURCES = {
  tanzilText: join(ROOT, 'sources/tanzil/quran-uthmani.xml'),
  tanzilMetadata: join(ROOT, 'sources/tanzil/quran-data.xml'),
  qulLayout: join(ROOT, 'sources/qul/mushaf-layout-v1.db'),
  qulText: join(ROOT, 'sources/qul/words-text.db'),
  qulGlyphs: join(ROOT, 'sources/qul/words-glyph-v1.json'),
};
const OUT = join(ROOT, 'dist/mushaf-v1.json');

export function mergeSources(
  text: TanzilText,
  meta: TanzilMetadata,
  qul: QulMapped,
): MushafDataset {
  const wordCounts = new Map<string, number>();
  for (const w of qul.words) {
    const k = `${w.surah}:${w.ayah}`;
    wordCounts.set(k, (wordCounts.get(k) ?? 0) + 1);
  }
  const juzStarts = [...meta.juzStarts].sort((a, b) => a.juz - b.juz);
  const juzOf = (surah: number, ayah: number) =>
    juzStarts.filter((j) => j.surah < surah || (j.surah === surah && j.ayah <= ayah)).length;

  return {
    version: 'madani-hafs-v1',
    surahs: meta.suras.map((s) => ({
      number: s.number,
      nameAr: s.nameAr,
      ayahCount: s.ayahCount,
    })),
    ayahs: text.ayahs.map((a, i) => ({
      surah: a.surah,
      ayah: a.ayah,
      globalIndex: i + 1,
      juz: juzOf(a.surah, a.ayah),
      textUthmani: a.text,
      wordCount: wordCounts.get(`${a.surah}:${a.ayah}`) ?? 0,
    })),
    words: qul.words,
    pages: qul.pages,
  };
}

/** Deterministic JSON: fixed key order, one array element per line. */
export function serialize(ds: MushafDataset): string {
  const word = (w: MushafWord) => ({
    surah: w.surah,
    ayah: w.ayah,
    wordIndex: w.wordIndex,
    page: w.page,
    line: w.line,
    text: w.text,
    ...(w.glyph === undefined ? {} : { glyph: w.glyph }),
  });
  const sections: [string, unknown[]][] = [
    [
      'surahs',
      ds.surahs.map((s) => ({ number: s.number, nameAr: s.nameAr, ayahCount: s.ayahCount })),
    ],
    [
      'ayahs',
      ds.ayahs.map((a) => ({
        surah: a.surah,
        ayah: a.ayah,
        globalIndex: a.globalIndex,
        juz: a.juz,
        textUthmani: a.textUthmani,
        wordCount: a.wordCount,
      })),
    ],
    ['words', ds.words.map(word)],
    ['pages', ds.pages.map((p) => ({ page: p.page, lineCount: p.lineCount }))],
  ];
  const body = sections.map(
    ([name, items]) =>
      `${JSON.stringify(name)}:[\n${items.map((item) => JSON.stringify(item)).join(',\n')}\n]`,
  );
  return `{${JSON.stringify('version')}:${JSON.stringify(ds.version)},\n${body.join(',\n')}\n}\n`;
}

function main(): number {
  const required = [SOURCES.tanzilText, SOURCES.tanzilMetadata, SOURCES.qulLayout, SOURCES.qulText];
  const missing = required.filter((p) => !existsSync(p));
  if (missing.length > 0) {
    console.error('Missing source files (see packages/quran-data/README.md):');
    for (const p of missing) console.error(`  ${p}`);
    return 1;
  }

  const text = parseTanzilText(readFileSync(SOURCES.tanzilText, 'utf8'));
  const meta = parseTanzilMetadata(readFileSync(SOURCES.tanzilMetadata, 'utf8'));
  const glyphs = existsSync(SOURCES.qulGlyphs)
    ? parseQulWordsJson(readFileSync(SOURCES.qulGlyphs, 'utf8'))
    : undefined;
  const qul = mapQulWords(readQulLayout(SOURCES.qulLayout), readQulWords(SOURCES.qulText), glyphs);
  const ds = mergeSources(text, meta, qul);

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

  const json = serialize(ds);
  const sha = createHash('sha256').update(json, 'utf8').digest('hex');
  mkdirSync(join(ROOT, 'dist'), { recursive: true });
  writeFileSync(OUT, json, 'utf8');
  writeFileSync(`${OUT}.sha256`, `${sha}  mushaf-v1.json\n`, 'utf8');
  writeFileSync(join(ROOT, 'dist/TANZIL-NOTICE.txt'), `${text.notice}\n`, 'utf8');
  writeFileSync(join(ROOT, 'HAFIZ-REVIEW.md'), renderHafizReview(ds, DIACRITIC_EXCEPTIONS), 'utf8');
  console.log(`OK ${ds.surahs.length} surahs, ${ds.ayahs.length} ayahs, ${ds.pages.length} pages`);
  console.log(glyphs ? 'Glyphs included (QPC V1).' : 'Glyphs omitted (no glyph source).');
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
