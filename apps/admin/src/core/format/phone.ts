const ARABIC_INDIC_ZERO = 0x0660;
const PERSIAN_ZERO = 0x06f0;

/**
 * What the admin typed, as the API expects it: Arabic-Indic and Persian digits become ASCII,
 * spaces, dashes, dots and brackets go. The API decides whether the number is valid.
 */
export function normalizePhone(input: string): string {
  return input
    .replace(/[٠-٩]/g, (d) => String(d.charCodeAt(0) - ARABIC_INDIC_ZERO))
    .replace(/[۰-۹]/g, (d) => String(d.charCodeAt(0) - PERSIAN_ZERO))
    .replace(/[\s\-.()‎‏]/g, '');
}

const SYRIA = '+963';
const toArabicDigits = (s: string) =>
  s.replace(/[0-9]/g, (d) => String.fromCharCode(ARABIC_INDIC_ZERO + Number(d)));

/** The local form of a Syrian E.164 number ("0944123456"); null for any other country. */
function syrianLocal(e164: string): string | null {
  return e164.startsWith(SYRIA) ? `0${e164.slice(SYRIA.length)}` : null;
}

/**
 * An E.164 number as the admin reads it: "٠٩٤٤ ١٢٣ ٤٥٦" in Syria, else international. In Arabic
 * text the groups read right to left, ٠٩٤٤ first, like the approved mockups (measured in Chrome).
 */
export function formatPhone(e164: string): string {
  const local = syrianLocal(e164);
  if (local?.length === 10) {
    return toArabicDigits(`${local.slice(0, 4)} ${local.slice(4, 7)} ${local.slice(7)}`);
  }
  return toArabicDigits(e164);
}

/** Whether a search the admin typed (any digits, any spacing) is part of this number. */
export function phoneMatches(e164: string, query: string): boolean {
  const digits = normalizePhone(query).replace(/^\+/, '');
  if (!/^[0-9]+$/.test(digits)) return false;
  return e164.includes(digits) || (syrianLocal(e164)?.includes(digits) ?? false);
}
