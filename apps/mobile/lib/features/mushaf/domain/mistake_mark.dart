/// The kinds of recitation mistake, as the API names them.
enum MistakeType {
  forgot('FORGOT'),
  diacritics('DIACRITICS'),
  pronunciation('PRONUNCIATION'),
  hesitation('HESITATION'),
  tajweed('TAJWEED'),
  prompted('PROMPTED');

  const MistakeType(this.code);

  /// The API's code for this type.
  final String code;

  /// The type the API names [code], or null for one this app does not know.
  static MistakeType? fromCode(Object? code) {
    for (final type in values) {
      if (type.code == code) {
        return type;
      }
    }
    return null;
  }
}

/// A mistake drawn on a word of the mushaf page.
final class MistakeMark {
  const MistakeMark(this.type);

  final MistakeType type;

  @override
  bool operator ==(Object other) => other is MistakeMark && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'MistakeMark(${type.code})';
}
