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
