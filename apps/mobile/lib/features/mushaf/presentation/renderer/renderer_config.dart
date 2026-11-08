/// Which `MushafPageRenderer` draws the mushaf.
///
/// - [glyphExact]: the QPC V1 page fonts, one glyph per word, as printed.
/// - [fallback]: the word texts in KFGQPC Uthmanic HAFS on the same lines.
enum MushafRendererKind {
  glyphExact,
  fallback;

  /// The kind given by `--dart-define=MUSHAF_RENDERER=<name>`, [glyphExact]
  /// when it is not set.
  static MushafRendererKind fromEnvironment() =>
      parse(const String.fromEnvironment('MUSHAF_RENDERER'));

  /// [glyphExact] for an empty [name]; throws an [ArgumentError] for a name
  /// that is not a kind, so a mistyped define never goes unnoticed.
  static MushafRendererKind parse(String name) {
    if (name.isEmpty) {
      return glyphExact;
    }
    for (final kind in values) {
      if (kind.name == name) {
        return kind;
      }
    }
    throw ArgumentError.value(name, 'MUSHAF_RENDERER', 'Unknown renderer');
  }
}
