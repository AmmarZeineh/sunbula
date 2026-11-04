/**
 * Diacritic-level comparison of the two Uthmani encodings (Tanzil vs QPC/KFGQPC Hafs).
 *
 * Each function rewrites one source into a common form: only pairs that are two encodings of the
 * same mark are mapped, no vowel mark is ever dropped, and marks that only one source carries
 * (annotation signs) are removed. Everything else is compared code point by code point.
 * The rules, with the number of occurrences in the real sources, are documented in the README.
 */

/** Combining marks that may sit between a base letter and a following mark. */
const MARK_CHARS = '\u064B-\u065F\u0670\u06D6-\u06ED\u08F0-\u08F2';
const MARK = `[${MARK_CHARS}]`;

/** Tatweel + hamza above + fatha (either order) + alef ≡ alef with hamza + madda (أٓ). */
const HAMZA_FATHA_ALEF = /\u0640(?:\u0654\u064E|\u064E\u0654)\u0627/gu;
const ALEF_HAMZA_MADDA = '\u0623\u0653';

/** Pause marks, rub-el-hizb, sajdah sign, and the small high madda QPC uses to overline sajdah words. */
const QPC_ANNOTATIONS = /[\u06E4\u06D6-\u06DB\u06DE\u06E9]/gu;
/** Small high seen used as the sakta sign (anywhere except on a sad, where it is part of the word). */
const QPC_SAKTA = new RegExp(`([^${MARK_CHARS}\u0635]${MARK}*)\u06DC`, 'gu');

const QPC_MARKS: Record<string, string> = {
  '\u0652': '\u06DF', // QPC round sukun (silent letter) → Tanzil small high rounded zero
  '\u06E1': '\u0652', // QPC sukun → Tanzil sukun
  '\u0657': '\u064B', // QPC open fathatan → fathatan
  '\u065E': '\u064C', // QPC open dammatan → dammatan
  '\u0656': '\u064D', // QPC open kasratan → kasratan
  '\u08F0': '\u064B', // open fathatan (Unicode) → fathatan
  '\u08F1': '\u064C', // open dammatan (Unicode) → dammatan
  '\u08F2': '\u064D', // open kasratan (Unicode) → kasratan
};
const QPC_MARK_KEYS = new RegExp(`[${Object.keys(QPC_MARKS).join('')}]`, 'gu');

/** QPC writes ئ / ؤ as ya / waw + hamza below (U+0655), with the vowel before or after it. */
const QPC_HAMZA_ON_YA = new RegExp(`\u064A(${MARK}*)\u0655`, 'gu');
const QPC_HAMZA_ON_WAW = new RegExp(`\u0648(${MARK}*)\u0655`, 'gu');

/** Tanzil 2:72 writes the hamza as a mark on the superscript alef; QPC writes the letter ء. */
const TANZIL_HAMZA_ON_DAGGER_ALEF = /\u0670\u0654/gu;
/** Iqlab: Tanzil keeps the tanween before the small meem; QPC writes the single vowel. */
const TANZIL_IQLAB = /([\u064B-\u064D])([\u06E2\u06ED])/gu;
const TANWEEN_TO_VOWEL: Record<string, string> = {
  '\u064B': '\u064E',
  '\u064C': '\u064F',
  '\u064D': '\u0650',
};
/** Ishmam (12:11): Tanzil uses U+06EB, QPC the same sign as U+06EC. */
const TANZIL_ISHMAM = /\u06EB/gu;

/** Shared tail: tatweel and the dotless final ya (ى vs ي) are typesetting choices, not marks. */
function finish(text: string): string {
  return text.replace(/\u0640/gu, '').replace(/\u0649/gu, '\u064A');
}

export function tanzilDiacriticForm(text: string): string {
  return finish(
    text
      .replace(/\s/gu, '')
      .replace(HAMZA_FATHA_ALEF, ALEF_HAMZA_MADDA)
      .replace(TANZIL_HAMZA_ON_DAGGER_ALEF, '\u0670\u0621')
      .replace(
        TANZIL_IQLAB,
        (_, tanween: string, meem: string) => `${TANWEEN_TO_VOWEL[tanween] ?? tanween}${meem}`,
      )
      .replace(TANZIL_ISHMAM, '\u06EC'),
  );
}

export function qpcDiacriticForm(text: string): string {
  return finish(
    text
      .replace(/\s/gu, '')
      .replace(QPC_ANNOTATIONS, '')
      .replace(QPC_SAKTA, '$1')
      .replace(HAMZA_FATHA_ALEF, ALEF_HAMZA_MADDA)
      .replace(QPC_MARK_KEYS, (mark) => QPC_MARKS[mark] ?? mark)
      .replace(QPC_HAMZA_ON_YA, '\u0626$1')
      .replace(QPC_HAMZA_ON_WAW, '\u0624$1'),
  );
}

/** True when a Tanzil text uses tatweel + hamza + fatha + alef (the 277-word convention rule). */
export function hasTanzilHamzaFathaAlef(text: string): boolean {
  return new RegExp(HAMZA_FATHA_ALEF.source, 'u').test(text);
}

/** True when a QPC text uses alef-hamza + madda (the QPC side of the same rule). */
export function hasQpcAlefHamzaMadda(text: string): boolean {
  return text.includes(ALEF_HAMZA_MADDA);
}

export const hex = (s: string) =>
  [...s].map((c) => (c.codePointAt(0) ?? 0).toString(16).toUpperCase().padStart(4, '0')).join(' ');

/** The differing middle of two strings (with 2 code points of context), as code points. */
export function describeDifference(a: string, b: string): { left: string; right: string } {
  const x = [...a];
  const y = [...b];
  let start = 0;
  while (start < x.length && start < y.length && x[start] === y[start]) start++;
  let end = 0;
  while (
    end < x.length - start &&
    end < y.length - start &&
    x[x.length - 1 - end] === y[y.length - 1 - end]
  )
    end++;
  const from = Math.max(0, start - 2);
  return {
    left: hex(x.slice(from, Math.min(x.length, x.length - end + 2)).join('')),
    right: hex(y.slice(from, Math.min(y.length, y.length - end + 2)).join('')),
  };
}
