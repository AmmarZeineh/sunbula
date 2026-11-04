import type { MushafDataset, MushafWord } from './model';
import type { DiacriticException } from './diacritic-exceptions';
import { describeDifference, qpcDiacriticForm, tanzilDiacriticForm } from './diacritics';
import { normalize } from './normalize';

export type ValidationCode =
  | 'SURAH_COUNT'
  | 'AYAH_COUNT_MISMATCH'
  | 'GLOBAL_INDEX_SEQUENCE'
  | 'PAGE_SEQUENCE'
  | 'PAGE_START'
  | 'WORD_ORDER'
  | 'WORD_INDEX_SEQUENCE'
  | 'TEXT_MISMATCH'
  | 'DIACRITIC_MISMATCH'
  | 'DIACRITIC_EXCEPTION_STALE'
  | 'JUZ_START';

export interface ValidationIssue {
  code: ValidationCode;
  message: string;
  surah?: number;
  ayah?: number;
  page?: number;
}

export interface ValidateOptions {
  /** Expected ayah count per surah (index 0 = surah 1). */
  counts: readonly number[];
  /** Expected number of pages; when omitted only contiguity is checked. */
  pageCount?: number;
  /** Reference juz starts (e.g. Tanzil metadata); when omitted only juz contiguity is checked. */
  juzStarts?: readonly { juz: number; surah: number; ayah: number }[];
  /** Reference page starts (e.g. Tanzil metadata): the first word of each page. */
  pageStarts?: readonly { page: number; surah: number; ayah: number }[];
  /** Ruled word-level diacritic differences (see diacritic-exceptions.ts). */
  diacriticExceptions?: readonly DiacriticException[];
}

const key = (surah: number, ayah: number) => `${surah}:${ayah}`;

export function validate(ds: MushafDataset, opts: ValidateOptions): ValidationIssue[] {
  return [
    ...checkSurahs(ds, opts),
    ...checkGlobalIndex(ds),
    ...checkPages(ds, opts),
    ...checkWordOrder(ds),
    ...checkWordIndexes(ds),
    ...checkText(ds, opts),
    ...checkJuz(ds, opts),
  ];
}

function checkSurahs(ds: MushafDataset, { counts }: ValidateOptions): ValidationIssue[] {
  const issues: ValidationIssue[] = [];
  if (ds.surahs.length !== counts.length) {
    issues.push({
      code: 'SURAH_COUNT',
      message: `Expected ${counts.length} surahs, found ${ds.surahs.length}`,
    });
  }
  counts.forEach((expected, i) => {
    const surah = i + 1;
    const meta = ds.surahs[i];
    if (!meta || meta.number !== surah || meta.ayahCount !== expected) {
      issues.push({
        code: 'AYAH_COUNT_MISMATCH',
        surah,
        message: `Surah entry ${i} should be surah ${surah} with ${expected} ayahs, found ${JSON.stringify(meta)}`,
      });
    }
    const numbers = ds.ayahs.filter((a) => a.surah === surah).map((a) => a.ayah);
    const contiguous = numbers.length === expected && numbers.every((n, j) => n === j + 1);
    if (!contiguous) {
      issues.push({
        code: 'AYAH_COUNT_MISMATCH',
        surah,
        message: `Surah ${surah} should have ayahs 1..${expected}, found ${numbers.length} ayahs`,
      });
    }
  });
  return issues;
}

function checkGlobalIndex(ds: MushafDataset): ValidationIssue[] {
  const issues: ValidationIssue[] = [];
  ds.ayahs.forEach((a, i) => {
    const prev = ds.ayahs[i - 1];
    const ordered = !prev || a.surah > prev.surah || (a.surah === prev.surah && a.ayah > prev.ayah);
    if (a.globalIndex !== i + 1 || !ordered) {
      issues.push({
        code: 'GLOBAL_INDEX_SEQUENCE',
        surah: a.surah,
        ayah: a.ayah,
        message: `Ayah ${key(a.surah, a.ayah)} at position ${i + 1} has globalIndex ${a.globalIndex}`,
      });
    }
  });
  return issues;
}

function checkPages(ds: MushafDataset, opts: ValidateOptions): ValidationIssue[] {
  const issues: ValidationIssue[] = [];
  if (opts.pageCount !== undefined && ds.pages.length !== opts.pageCount) {
    issues.push({
      code: 'PAGE_SEQUENCE',
      message: `Expected ${opts.pageCount} pages, found ${ds.pages.length}`,
    });
  }
  const firstWord = new Map<number, MushafWord>();
  const maxLine = new Map<number, number>();
  for (const w of ds.words) {
    if (!firstWord.has(w.page)) firstWord.set(w.page, w);
    maxLine.set(w.page, Math.max(maxLine.get(w.page) ?? 0, w.line));
  }
  ds.pages.forEach((p, i) => {
    if (p.page !== i + 1) {
      issues.push({
        code: 'PAGE_SEQUENCE',
        page: p.page,
        message: `Page entry ${i} should be page ${i + 1}, found page ${p.page}`,
      });
    }
    const lines = maxLine.get(p.page);
    if (lines === undefined) {
      issues.push({ code: 'PAGE_SEQUENCE', page: p.page, message: `Page ${p.page} has no words` });
    } else if (lines > p.lineCount) {
      issues.push({
        code: 'PAGE_SEQUENCE',
        page: p.page,
        message: `Page ${p.page} has ${p.lineCount} lines but a word on line ${lines}`,
      });
    }
  });
  const known = new Set(ds.pages.map((p) => p.page));
  for (const page of firstWord.keys()) {
    if (!known.has(page)) {
      issues.push({
        code: 'PAGE_SEQUENCE',
        page,
        message: `Words are placed on page ${page}, which is not in the page list`,
      });
    }
  }
  for (const ref of opts.pageStarts ?? []) {
    const w = firstWord.get(ref.page);
    if (!w || w.surah !== ref.surah || w.ayah !== ref.ayah || w.wordIndex !== 1) {
      issues.push({
        code: 'PAGE_START',
        page: ref.page,
        surah: ref.surah,
        ayah: ref.ayah,
        message: `Page ${ref.page} should start at ${key(ref.surah, ref.ayah)}:1, starts at ${w ? `${key(w.surah, w.ayah)}:${w.wordIndex}` : 'nothing'}`,
      });
    }
  }
  return issues;
}

function checkWordOrder(ds: MushafDataset): ValidationIssue[] {
  const globalIndex = new Map(ds.ayahs.map((a) => [key(a.surah, a.ayah), a.globalIndex]));
  const issues: ValidationIssue[] = [];
  ds.words.forEach((w, i) => {
    const prev = ds.words[i - 1];
    if (!prev) return;
    const g = globalIndex.get(key(w.surah, w.ayah)) ?? 0;
    const pg = globalIndex.get(key(prev.surah, prev.ayah)) ?? 0;
    const textOrder = g > pg || (g === pg && w.wordIndex > prev.wordIndex);
    const layoutOrder = w.page > prev.page || (w.page === prev.page && w.line >= prev.line);
    if (!textOrder || !layoutOrder) {
      issues.push({
        code: 'WORD_ORDER',
        surah: w.surah,
        ayah: w.ayah,
        page: w.page,
        message: `Word ${key(w.surah, w.ayah)}:${w.wordIndex} (page ${w.page} line ${w.line}) follows ${key(prev.surah, prev.ayah)}:${prev.wordIndex} (page ${prev.page} line ${prev.line})`,
      });
    }
  });
  return issues;
}

function wordsByAyah(ds: MushafDataset): Map<string, MushafWord[]> {
  const map = new Map<string, MushafWord[]>();
  for (const w of ds.words) {
    const k = key(w.surah, w.ayah);
    const list = map.get(k) ?? [];
    list.push(w);
    map.set(k, list);
  }
  return map;
}

function checkWordIndexes(ds: MushafDataset): ValidationIssue[] {
  const issues: ValidationIssue[] = [];
  const byAyah = wordsByAyah(ds);
  for (const a of ds.ayahs) {
    const indexes = (byAyah.get(key(a.surah, a.ayah)) ?? [])
      .map((w) => w.wordIndex)
      .sort((x, y) => x - y);
    const ok =
      a.wordCount >= 1 && indexes.length === a.wordCount && indexes.every((n, i) => n === i + 1);
    if (!ok) {
      issues.push({
        code: 'WORD_INDEX_SEQUENCE',
        surah: a.surah,
        ayah: a.ayah,
        message: `Ayah ${key(a.surah, a.ayah)} declares ${a.wordCount} words, has word indexes [${indexes.join(',')}]`,
      });
    }
    byAyah.delete(key(a.surah, a.ayah));
  }
  for (const [k, words] of byAyah) {
    const [w] = words;
    issues.push({
      code: 'WORD_INDEX_SEQUENCE',
      surah: w?.surah,
      ayah: w?.ayah,
      message: `${words.length} word(s) belong to ${k}, which is not in the ayah list`,
    });
  }
  return issues;
}

const skeleton = (text: string) => normalize(text).replace(/\s/g, '');

const codePoints = (s: string) => [...s].map((c) => c.codePointAt(0) ?? 0);
const samePoints = (s: string, points: readonly number[]) => {
  const actual = codePoints(s);
  return actual.length === points.length && actual.every((p, i) => p === points[i]);
};

function checkText(ds: MushafDataset, opts: ValidateOptions): ValidationIssue[] {
  const issues: ValidationIssue[] = [];
  const byAyah = wordsByAyah(ds);
  const exceptionsByAyah = new Map<string, DiacriticException[]>();
  for (const e of opts.diacriticExceptions ?? []) {
    const list = exceptionsByAyah.get(key(e.surah, e.ayah)) ?? [];
    list.push(e);
    exceptionsByAyah.set(key(e.surah, e.ayah), list);
  }
  for (const a of ds.ayahs) {
    const words = [...(byAyah.get(key(a.surah, a.ayah)) ?? [])].sort(
      (x, y) => x.wordIndex - y.wordIndex,
    );
    const fromWords = words.map((w) => w.text).join(' ');
    if (skeleton(fromWords) !== skeleton(a.textUthmani)) {
      issues.push({
        code: 'TEXT_MISMATCH',
        surah: a.surah,
        ayah: a.ayah,
        message: `Ayah ${key(a.surah, a.ayah)}: Tanzil "${a.textUthmani}" vs QUL words "${fromWords}"`,
      });
      continue;
    }

    // Pinned exceptions: drop the pinned word from both sides only if both match exactly.
    let tanzilWords = a.textUthmani.split(' ');
    let qulWords = words;
    for (const e of exceptionsByAyah.get(key(a.surah, a.ayah)) ?? []) {
      const tw = tanzilWords[e.word - 1];
      const qw = words.find((w) => w.wordIndex === e.word);
      const pinned =
        tw !== undefined &&
        qw !== undefined &&
        samePoints(tw, e.tanzil) &&
        samePoints(qw.text, e.qpc);
      const stillDiffers = pinned && tanzilDiacriticForm(tw) !== qpcDiacriticForm(qw.text);
      if (!pinned || !stillDiffers) {
        issues.push({
          code: 'DIACRITIC_EXCEPTION_STALE',
          surah: a.surah,
          ayah: a.ayah,
          message: `Exception ${key(e.surah, e.ayah)} word ${e.word} no longer matches the sources (Tanzil "${tw ?? ''}", QUL "${qw?.text ?? ''}")`,
        });
        continue;
      }
      tanzilWords = tanzilWords.map((w, i) => (i === e.word - 1 ? '' : w));
      qulWords = qulWords.filter((w) => w.wordIndex !== e.word);
    }

    const tanzil = tanzilDiacriticForm(tanzilWords.join(' '));
    const qpc = qpcDiacriticForm(qulWords.map((w) => w.text).join(' '));
    if (tanzil !== qpc) {
      const diff = describeDifference(tanzil, qpc);
      issues.push({
        code: 'DIACRITIC_MISMATCH',
        surah: a.surah,
        ayah: a.ayah,
        message: `Ayah ${key(a.surah, a.ayah)}: Tanzil [${diff.left}] vs QUL [${diff.right}] (Tanzil "${a.textUthmani}", QUL "${fromWords}")`,
      });
    }
  }
  const ayahKeys = new Set(ds.ayahs.map((a) => key(a.surah, a.ayah)));
  for (const e of opts.diacriticExceptions ?? []) {
    if (!ayahKeys.has(key(e.surah, e.ayah))) {
      issues.push({
        code: 'DIACRITIC_EXCEPTION_STALE',
        surah: e.surah,
        ayah: e.ayah,
        message: `Exception ${key(e.surah, e.ayah)} refers to an ayah that is not in the dataset`,
      });
    }
  }
  return issues;
}

function checkJuz(ds: MushafDataset, opts: ValidateOptions): ValidationIssue[] {
  const issues: ValidationIssue[] = [];
  const starts: { juz: number; surah: number; ayah: number }[] = [];
  ds.ayahs.forEach((a, i) => {
    const prevJuz = ds.ayahs[i - 1]?.juz ?? 0;
    if (a.juz === prevJuz) return;
    if (a.juz !== prevJuz + 1) {
      issues.push({
        code: 'JUZ_START',
        surah: a.surah,
        ayah: a.ayah,
        message: `Ayah ${key(a.surah, a.ayah)} is in juz ${a.juz} right after juz ${prevJuz}`,
      });
    }
    starts.push({ juz: a.juz, surah: a.surah, ayah: a.ayah });
  });
  if (opts.juzStarts) {
    const actual = new Map(starts.map((s) => [s.juz, s]));
    const expectedJuz = new Set(opts.juzStarts.map((s) => s.juz));
    for (const ref of opts.juzStarts) {
      const s = actual.get(ref.juz);
      if (!s || s.surah !== ref.surah || s.ayah !== ref.ayah) {
        issues.push({
          code: 'JUZ_START',
          surah: ref.surah,
          ayah: ref.ayah,
          message: `Juz ${ref.juz} should start at ${key(ref.surah, ref.ayah)}, starts at ${s ? key(s.surah, s.ayah) : 'nothing'}`,
        });
      }
    }
    for (const s of starts) {
      if (!expectedJuz.has(s.juz)) {
        issues.push({
          code: 'JUZ_START',
          surah: s.surah,
          ayah: s.ayah,
          message: `Juz ${s.juz} is not in the reference juz list`,
        });
      }
    }
  }
  return issues;
}
