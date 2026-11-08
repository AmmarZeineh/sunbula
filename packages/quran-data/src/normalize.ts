/**
 * Letter skeleton used only to compare two encodings of the same Quran text (Tanzil vs QUL).
 * Never use the result for display.
 *
 * 1. Combining hamza (U+0654 above, U+0655 below) is first folded into a letter, because the
 *    sources encode the same hamza differently (QPC writes ئ as ya + kasra + hamza below; Tanzil
 *    writes one ء as a hamza mark after ra in 2:72):
 *    ya/alef maqsura + hamza → ئ, waw + hamza → ؤ, any other letter + hamza → letter + ء.
 *    A hamza mark on tatweel is dropped (both sources use it, but not always in the same words).
 * 2. Removes harakat/tanween/shadda/sukun and other combining marks (U+064B–U+065F), the
 *    superscript alef (U+0670), Quranic annotation marks (U+0610–U+061A, U+06D6–U+06ED), Arabic
 *    Extended-A Quranic marks such as QPC open tanween (U+08D3–U+08FF), and tatweel (U+0640).
 * 3. Unifies alef forms (أ إ آ ٱ → ا) and alef maqsura (ى → ي).
 *
 * Hamza (ء) and its carriers (ؤ ئ) are kept as letters.
 */
const OTHER_MARKS = '\u0610-\u061A\u064B-\u0653\u0656-\u065F\u0670\u06D6-\u06ED\u08D3-\u08FF';
const HAMZA_ON_YA = new RegExp(`[\u064A\u0649]([${OTHER_MARKS}]*)[\u0654\u0655]`, 'gu');
const HAMZA_ON_WAW = new RegExp(`\u0648([${OTHER_MARKS}]*)[\u0654\u0655]`, 'gu');
const HAMZA_ON_TATWEEL = new RegExp(`\u0640([${OTHER_MARKS}]*)[\u0654\u0655]`, 'gu');
const HAMZA_AFTER_LETTER = new RegExp(`([\u0621-\u064A])([${OTHER_MARKS}]*)[\u0654\u0655]`, 'gu');
const MARKS = new RegExp(`[${OTHER_MARKS}\u0654\u0655\u0640]`, 'gu');
const ALEF_VARIANTS = /[\u0622\u0623\u0625\u0671]/gu;
const ALEF_MAQSURA = /\u0649/gu;

export function normalize(text: string): string {
  return text
    .replace(HAMZA_ON_YA, '\u0626$1')
    .replace(HAMZA_ON_WAW, '\u0624$1')
    .replace(HAMZA_ON_TATWEEL, '$1')
    .replace(HAMZA_AFTER_LETTER, '$1$2\u0621')
    .replace(MARKS, '')
    .replace(ALEF_VARIANTS, '\u0627')
    .replace(ALEF_MAQSURA, '\u064A');
}
