import '../../mushaf/domain/surah.dart';

/// [text] spelled loosely for searching: no diacritics, Quranic marks or
/// tatweel, and the hamza and alif forms (أ إ آ ٱ), ة, ى, ؤ and ئ folded to
/// ا, ه, ي, و and ي.
String normalizeArabic(String text) {
  final out = StringBuffer();
  for (final unit in text.trim().toLowerCase().runes) {
    if ((unit >= 0x064B && unit <= 0x065F) ||
        unit == 0x0670 ||
        unit == 0x0640 ||
        (unit >= 0x06D6 && unit <= 0x06ED)) {
      continue;
    }
    out.writeCharCode(switch (unit) {
      0x0623 || 0x0625 || 0x0622 || 0x0671 => 0x0627,
      0x0629 => 0x0647,
      0x0649 || 0x0626 => 0x064A,
      0x0624 => 0x0648,
      _ => unit,
    });
  }
  return out.toString().replaceAll(RegExp(r'\s+'), ' ');
}

/// The mushaf page [query] names, typed in Eastern or Latin digits, or null
/// when it is not a page number from 1 to 604.
int? pageNumberOf(String query) {
  final digits = StringBuffer();
  for (final unit in query.trim().runes) {
    if (unit >= 0x30 && unit <= 0x39) {
      digits.writeCharCode(unit);
    } else if (unit >= 0x0660 && unit <= 0x0669) {
      digits.writeCharCode(0x30 + unit - 0x0660);
    } else if (unit >= 0x06F0 && unit <= 0x06F9) {
      digits.writeCharCode(0x30 + unit - 0x06F0);
    } else {
      return null;
    }
  }
  final page = int.tryParse(digits.toString());
  return page != null && page >= 1 && page <= 604 ? page : null;
}

/// The surahs of [all] whose name contains [query] (spelled loosely; a
/// leading "سورة" is ignored), in mushaf order. All of them for a blank
/// query.
List<Surah> matchSurahs(List<Surah> all, String query) {
  var needle = normalizeArabic(query);
  if (needle == 'سوره' || needle.startsWith('سوره ')) {
    needle = needle.substring('سوره'.length).trim();
  }
  if (needle.isEmpty) {
    return all;
  }
  return [
    for (final surah in all)
      if (normalizeArabic(surah.nameAr).contains(needle)) surah,
  ];
}
