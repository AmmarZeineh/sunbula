// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'correct_recitation_dto_from.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CorrectRecitationDtoFrom extends CorrectRecitationDtoFrom {
  @override
  final int surah;
  @override
  final int ayah;

  factory _$CorrectRecitationDtoFrom([
    void Function(CorrectRecitationDtoFromBuilder)? updates,
  ]) => (CorrectRecitationDtoFromBuilder()..update(updates))._build();

  _$CorrectRecitationDtoFrom._({required this.surah, required this.ayah})
    : super._();
  @override
  CorrectRecitationDtoFrom rebuild(
    void Function(CorrectRecitationDtoFromBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  CorrectRecitationDtoFromBuilder toBuilder() =>
      CorrectRecitationDtoFromBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CorrectRecitationDtoFrom &&
        surah == other.surah &&
        ayah == other.ayah;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, surah.hashCode);
    _$hash = $jc(_$hash, ayah.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CorrectRecitationDtoFrom')
          ..add('surah', surah)
          ..add('ayah', ayah))
        .toString();
  }
}

class CorrectRecitationDtoFromBuilder
    implements
        Builder<CorrectRecitationDtoFrom, CorrectRecitationDtoFromBuilder> {
  _$CorrectRecitationDtoFrom? _$v;

  int? _surah;
  int? get surah => _$this._surah;
  set surah(int? surah) => _$this._surah = surah;

  int? _ayah;
  int? get ayah => _$this._ayah;
  set ayah(int? ayah) => _$this._ayah = ayah;

  CorrectRecitationDtoFromBuilder() {
    CorrectRecitationDtoFrom._defaults(this);
  }

  CorrectRecitationDtoFromBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _surah = $v.surah;
      _ayah = $v.ayah;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CorrectRecitationDtoFrom other) {
    _$v = other as _$CorrectRecitationDtoFrom;
  }

  @override
  void update(void Function(CorrectRecitationDtoFromBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CorrectRecitationDtoFrom build() => _build();

  _$CorrectRecitationDtoFrom _build() {
    final _$result =
        _$v ??
        _$CorrectRecitationDtoFrom._(
          surah: BuiltValueNullFieldError.checkNotNull(
            surah,
            r'CorrectRecitationDtoFrom',
            'surah',
          ),
          ayah: BuiltValueNullFieldError.checkNotNull(
            ayah,
            r'CorrectRecitationDtoFrom',
            'ayah',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
