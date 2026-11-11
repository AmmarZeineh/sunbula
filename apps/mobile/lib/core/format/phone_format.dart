/// A Syrian number as people write it: +963944123456 → 0944 123 456.
/// Anything else is shown as stored.
String formatPhone(String e164) {
  const country = '+963';
  if (!e164.startsWith(country)) {
    return e164;
  }
  final national = '0${e164.substring(country.length)}';
  if (national.length != 10) {
    return national;
  }
  return '${national.substring(0, 4)} '
      '${national.substring(4, 7)} '
      '${national.substring(7)}';
}
