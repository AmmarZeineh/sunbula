const numbers = new Intl.NumberFormat('ar-SY');
const plural = new Intl.PluralRules('ar');

export function arabicNumber(n: number): string {
  return numbers.format(n);
}

type Forms = Record<Intl.LDMLPluralRule, (n: string) => string>;

function count(n: number, forms: Forms): string {
  return forms[plural.select(n)](arabicNumber(n));
}

// Provisional: not in a mockup (the mockup shows "٣ مساجد").
export function countMosques(n: number): string {
  return count(n, {
    zero: () => 'لا مساجد',
    one: () => 'مسجد واحد',
    two: () => 'مسجدان',
    few: (x) => `${x} مساجد`,
    many: (x) => `${x} مسجدًا`,
    other: (x) => `${x} مسجد`,
  });
}

/** The phone app's `inviteValidDays`. */
export function validDays(n: number): string {
  return count(n, {
    zero: (x) => `صالح لمدة ${x} يوم`,
    one: () => 'صالح ليوم واحد',
    two: () => 'صالح ليومين',
    few: (x) => `صالح لمدة ${x} أيام`,
    many: (x) => `صالح لمدة ${x} يومًا`,
    other: (x) => `صالح لمدة ${x} يوم`,
  });
}
