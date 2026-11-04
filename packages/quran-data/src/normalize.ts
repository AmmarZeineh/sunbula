/**
 * Letter skeleton used only to compare two encodings of the same Quran text (Tanzil vs QUL).
 * Never use the result for display.
 *
 * Removes: harakat/tanween/shadda/sukun and other combining marks (U+064B–U+065F), the
 * superscript alef (U+0670), Quranic annotation marks (U+0610–U+061A, U+06D6–U+06ED), Arabic
 * Extended-A Quranic marks such as QPC open tanween (U+08D3–U+08FF), and tatweel (U+0640).
 * Unifies alef forms (أ إ آ ٱ → ا) and alef maqsura (ى → ي).
 * Hamza (ء) and its carriers (ؤ ئ) are kept as letters.
 */
const MARKS = /[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u08D3-\u08FF\u0640]/gu;
const ALEF_VARIANTS = /[\u0622\u0623\u0625\u0671]/gu;
const ALEF_MAQSURA = /\u0649/gu;

export function normalize(text: string): string {
  return text.replace(MARKS, '').replace(ALEF_VARIANTS, '\u0627').replace(ALEF_MAQSURA, '\u064A');
}
