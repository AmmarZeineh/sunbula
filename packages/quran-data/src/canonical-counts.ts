/**
 * Ayah count of each surah (index 0 = Al-Fatiha) in the Kufan count used by the Hafs
 * riwaya and the Madani mushaf: 114 surahs, 6236 ayahs. Cross-checked against Tanzil
 * metadata in test/canonical-counts.spec.ts.
 */
// prettier-ignore
export const CANONICAL_AYAH_COUNTS: readonly number[] = Object.freeze([
  7, 286, 200, 176, 120, 165, 206, 75, 129, 109, // 1–10
  123, 111, 43, 52, 99, 128, 111, 110, 98, 135, // 11–20
  112, 78, 118, 64, 77, 227, 93, 88, 69, 60, // 21–30
  34, 30, 73, 54, 45, 83, 182, 88, 75, 85, // 31–40
  54, 53, 89, 59, 37, 35, 38, 29, 18, 45, // 41–50
  60, 49, 62, 55, 78, 96, 29, 22, 24, 13, // 51–60
  14, 11, 11, 18, 12, 12, 30, 52, 52, 44, // 61–70
  28, 28, 20, 56, 40, 31, 50, 40, 46, 42, // 71–80
  29, 19, 36, 25, 22, 17, 19, 26, 30, 20, // 81–90
  15, 21, 11, 8, 8, 19, 5, 8, 8, 11, // 91–100
  11, 8, 3, 9, 5, 4, 7, 3, 6, 3, // 101–110
  5, 4, 5, 6, // 111–114
]);

export const SURAH_COUNT = 114;
export const AYAH_COUNT = 6236;
export const PAGE_COUNT = 604;
export const JUZ_COUNT = 30;

const total = CANONICAL_AYAH_COUNTS.reduce((sum, n) => sum + n, 0);
if (CANONICAL_AYAH_COUNTS.length !== SURAH_COUNT || total !== AYAH_COUNT) {
  throw new Error(
    `CANONICAL_AYAH_COUNTS is corrupt: ${CANONICAL_AYAH_COUNTS.length} surahs, ${total} ayahs`,
  );
}
