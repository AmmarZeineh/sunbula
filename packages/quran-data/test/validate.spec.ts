import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { parseTanzilMetadata } from '../src/adapters/tanzil';
import { CANONICAL_AYAH_COUNTS } from '../src/canonical-counts';
import { DIACRITIC_EXCEPTIONS, type DiacriticException } from '../src/diacritic-exceptions';
import type { MushafDataset } from '../src/model';
import { validate } from '../src/validate';
import {
  FIXTURE_COUNTS,
  alterWord,
  dropAyah,
  fixture,
  removePage,
  swapWords,
} from './fixtures/dataset';

const opts = { counts: FIXTURE_COUNTS };

describe('validate (synthetic fixture)', () => {
  it('accepts the synthetic fixture', () => {
    expect(validate(fixture, { counts: FIXTURE_COUNTS })).toEqual([]);
  });

  it('reports a missing ayah', () => {
    expect(validate(dropAyah(fixture, 1, 3), opts)).toContainEqual(
      expect.objectContaining({ code: 'AYAH_COUNT_MISMATCH', surah: 1 }),
    );
  });

  it('reports a word whose skeleton differs from Tanzil', () => {
    expect(validate(alterWord(fixture, 1, 2, 1, 'X'), opts)).toContainEqual(
      expect.objectContaining({ code: 'TEXT_MISMATCH', surah: 1, ayah: 2 }),
    );
  });

  it('reports a word that lost its diacritics as DIACRITIC_MISMATCH only', () => {
    expect(validate(alterWord(fixture, 1, 2, 1, 'كتب'), opts)).toEqual([
      expect.objectContaining({ code: 'DIACRITIC_MISMATCH', surah: 1, ayah: 2 }),
    ]);
  });

  it('reports a fatha written as a kasra', () => {
    expect(validate(alterWord(fixture, 1, 2, 1, 'كِتَبَ'), opts)).toEqual([
      expect.objectContaining({ code: 'DIACRITIC_MISMATCH', surah: 1, ayah: 2 }),
    ]);
  });

  it('reports a page gap', () => {
    expect(validate(removePage(fixture, 2), opts)).toContainEqual(
      expect.objectContaining({ code: 'PAGE_SEQUENCE' }),
    );
  });

  it('reports a page count other than expected', () => {
    expect(validate(fixture, { ...opts, pageCount: 604 })).toContainEqual(
      expect.objectContaining({ code: 'PAGE_SEQUENCE' }),
    );
  });

  it('reports words out of mushaf order', () => {
    expect(validate(swapWords(fixture, 0, 1), opts)).toContainEqual(
      expect.objectContaining({ code: 'WORD_ORDER' }),
    );
  });

  it('reports a word placed on an earlier line than the word before it', () => {
    const ds = structuredClone(fixture);
    ds.words = ds.words.map((w, i) => (i === 4 ? { ...w, line: 1 } : w));
    expect(validate(ds, opts)).toContainEqual(expect.objectContaining({ code: 'WORD_ORDER' }));
  });

  it('reports a surah count other than expected', () => {
    expect(validate(fixture, { counts: [3, 2, 1] })).toContainEqual(
      expect.objectContaining({ code: 'SURAH_COUNT' }),
    );
  });

  it('reports a broken global index sequence', () => {
    const ds = structuredClone(fixture);
    ds.ayahs = ds.ayahs.map((a, i) => (i === 3 ? { ...a, globalIndex: 7 } : a));
    expect(validate(ds, opts)).toContainEqual(
      expect.objectContaining({ code: 'GLOBAL_INDEX_SEQUENCE', surah: 2, ayah: 1 }),
    );
  });

  it('reports a word index gap inside an ayah', () => {
    const ds = structuredClone(fixture);
    ds.words = ds.words.filter((w) => !(w.surah === 2 && w.ayah === 2 && w.wordIndex === 2));
    expect(validate(ds, opts)).toContainEqual(
      expect.objectContaining({ code: 'WORD_INDEX_SEQUENCE', surah: 2, ayah: 2 }),
    );
  });

  it('reports juz boundaries that differ from the reference', () => {
    const juzStarts = [
      { juz: 1, surah: 1, ayah: 1 },
      { juz: 2, surah: 1, ayah: 3 },
    ];
    expect(validate(fixture, { ...opts, juzStarts })).toContainEqual(
      expect.objectContaining({ code: 'JUZ_START' }),
    );
  });

  it('reports a juz sequence that skips a juz', () => {
    const ds = structuredClone(fixture);
    for (const a of ds.ayahs) if (a.surah === 2) a.juz = 3;
    expect(validate(ds, opts)).toContainEqual(expect.objectContaining({ code: 'JUZ_START' }));
  });

  it('reports page starts that differ from the reference', () => {
    const pageStarts = [
      { page: 1, surah: 1, ayah: 1 },
      { page: 2, surah: 1, ayah: 3 },
      { page: 3, surah: 2, ayah: 2 },
    ];
    expect(validate(fixture, { ...opts, pageStarts })).toContainEqual(
      expect.objectContaining({ code: 'PAGE_START', page: 3 }),
    );
  });

  it('accepts matching juz and page references', () => {
    const juzStarts = [
      { juz: 1, surah: 1, ayah: 1 },
      { juz: 2, surah: 2, ayah: 1 },
    ];
    const pageStarts = [
      { page: 1, surah: 1, ayah: 1 },
      { page: 2, surah: 1, ayah: 3 },
      { page: 3, surah: 2, ayah: 1 },
    ];
    expect(validate(fixture, { ...opts, pageCount: 3, juzStarts, pageStarts })).toEqual([]);
  });
});

describe('diacritic exceptions', () => {
  const points = (s: string) => [...s].map((c) => c.codePointAt(0) ?? 0);
  // Fixture word 1:2:1 written with a kasra in QUL where Tanzil has a fatha.
  const tanzilWord = 'كَتَبَ';
  const qulWord = 'كِتَبَ';
  const ds = alterWord(fixture, 1, 2, 1, qulWord);
  const exception: DiacriticException = {
    surah: 1,
    ayah: 2,
    word: 1,
    tanzil: points(tanzilWord),
    qpc: points(qulWord),
    reason: 'test',
  };
  const withExceptions = (...diacriticExceptions: DiacriticException[]) => ({
    ...opts,
    diacriticExceptions,
  });

  it('suppresses exactly its pinned mismatch', () => {
    expect(validate(ds, opts)).toContainEqual(
      expect.objectContaining({ code: 'DIACRITIC_MISMATCH', surah: 1, ayah: 2 }),
    );
    expect(validate(ds, withExceptions(exception))).toEqual([]);
  });

  it('fails again when the QUL side differs by one code point from the pin', () => {
    const changed = alterWord(fixture, 1, 2, 1, 'كُتَبَ');
    const issues = validate(changed, withExceptions(exception));
    expect(issues).toContainEqual(expect.objectContaining({ code: 'DIACRITIC_MISMATCH' }));
    expect(issues).toContainEqual(expect.objectContaining({ code: 'DIACRITIC_EXCEPTION_STALE' }));
  });

  it('fails again when the Tanzil side differs by one code point from the pin', () => {
    const pinnedTanzil = [...exception.tanzil.slice(0, -1), 0x064f];
    const issues = validate(ds, withExceptions({ ...exception, tanzil: pinnedTanzil }));
    expect(issues).toContainEqual(expect.objectContaining({ code: 'DIACRITIC_MISMATCH' }));
  });

  it('still reports another difference in the same ayah', () => {
    const twoChanges = alterWord(ds, 1, 2, 2, 'ٱلطِّالِبُ');
    expect(validate(twoChanges, withExceptions(exception))).toContainEqual(
      expect.objectContaining({ code: 'DIACRITIC_MISMATCH', surah: 1, ayah: 2 }),
    );
  });

  it('reports an exception that no longer applies', () => {
    expect(validate(fixture, withExceptions(exception))).toContainEqual(
      expect.objectContaining({ code: 'DIACRITIC_EXCEPTION_STALE', surah: 1, ayah: 2 }),
    );
  });
});

const realPath = join(__dirname, '..', 'dist', 'mushaf-v1.json');
const realDataPresent = existsSync(realPath);
const describeIf = (condition: boolean) => (condition ? describe : describe.skip);

describeIf(realDataPresent)('real Madani dataset', () => {
  const real = realDataPresent
    ? (JSON.parse(readFileSync(realPath, 'utf8')) as MushafDataset)
    : fixture;
  const wordsOf = (surah: number, ayah: number) =>
    real.words.filter((w) => w.surah === surah && w.ayah === ayah);
  const onPage = (page: number) => real.words.filter((w) => w.page === page);

  it('has no validation errors', () => {
    expect(
      validate(real, {
        counts: CANONICAL_AYAH_COUNTS,
        pageCount: 604,
        diacriticExceptions: DIACRITIC_EXCEPTIONS,
      }),
    ).toEqual([]);
  });

  const metadataPath = join(__dirname, '..', 'sources', 'tanzil', 'quran-data.xml');
  describeIf(existsSync(metadataPath))('against Tanzil metadata', () => {
    it('has the juz and page starts of Tanzil', () => {
      const meta = parseTanzilMetadata(readFileSync(metadataPath, 'utf8'));
      expect(meta.juzStarts).toHaveLength(30);
      expect(meta.pageStarts).toHaveLength(604);
      const issues = validate(real, {
        counts: CANONICAL_AYAH_COUNTS,
        pageCount: 604,
        juzStarts: meta.juzStarts,
        pageStarts: meta.pageStarts,
        diacriticExceptions: DIACRITIC_EXCEPTIONS,
      });
      expect(issues).toEqual([]);
    });
  });

  it('has 114 surahs, 6236 ayahs, 604 pages', () => {
    expect(real.surahs).toHaveLength(114);
    expect(real.ayahs).toHaveLength(6236);
    expect(real.pages).toHaveLength(604);
  });

  it('page 1 is Al-Fatiha 1–7', () => {
    const page1 = onPage(1);
    expect(page1.every((w) => w.surah === 1)).toBe(true);
    expect([...new Set(page1.map((w) => w.ayah))]).toEqual([1, 2, 3, 4, 5, 6, 7]);
  });

  it('Al-Baqarah starts on page 2', () => {
    expect(wordsOf(2, 1)[0]?.page).toBe(2);
  });

  it('An-Naba starts on page 582 and juz 30 starts at 78:1', () => {
    expect(wordsOf(78, 1)[0]?.page).toBe(582);
    const firstJuz30 = real.ayahs.find((a) => a.juz === 30);
    expect(firstJuz30).toMatchObject({ surah: 78, ayah: 1 });
  });

  it('page 604 holds Al-Ikhlas, Al-Falaq, An-Nas only', () => {
    expect([...new Set(onPage(604).map((w) => w.surah))]).toEqual([112, 113, 114]);
    expect(wordsOf(112, 1)[0]?.page).toBe(604);
  });

  it('Al-Baqarah has 286 ayahs', () => {
    expect(real.surahs[1]).toMatchObject({ number: 2, ayahCount: 286 });
    expect(real.ayahs.filter((a) => a.surah === 2)).toHaveLength(286);
  });
});
