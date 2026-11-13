/// U+2066 LEFT-TO-RIGHT ISOLATE and U+2069 POP DIRECTIONAL ISOLATE.
///
/// The app's paragraphs run right to left. In one, each group of digits of
/// "0944 123 456" is a left-to-right run of its own and the spaces between
/// them take the paragraph's direction, so the groups are laid out from the
/// right and the number reads "456 123 0944"; the "+" of a foreign number
/// likewise jumps to its right-hand end. Between these two marks the number
/// is one left-to-right unit whatever surrounds it, and the text around it
/// is laid out as if the number were a single neutral character.
const String _leftToRightIsolate = '\u2066';
const String _popDirectionalIsolate = '\u2069';

/// A phone number for showing on screen. A Syrian number as people write
/// it: +963944123456 → 0944 123 456; anything else as stored.
///
/// The result is wrapped in a left-to-right isolate, so it reads in the
/// right order in any text, alone or inside a sentence. It is for display
/// only: what is dialled, copied or sent is the stored number itself.
String formatPhone(String e164) =>
    '$_leftToRightIsolate${_written(e164)}$_popDirectionalIsolate';

String _written(String e164) {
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
