// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'correct_recitation_dto_mistakes_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CorrectRecitationDtoMistakesInnerTypeEnum
_$correctRecitationDtoMistakesInnerTypeEnum_FORGOT =
    const CorrectRecitationDtoMistakesInnerTypeEnum._('FORGOT');
const CorrectRecitationDtoMistakesInnerTypeEnum
_$correctRecitationDtoMistakesInnerTypeEnum_DIACRITICS =
    const CorrectRecitationDtoMistakesInnerTypeEnum._('DIACRITICS');
const CorrectRecitationDtoMistakesInnerTypeEnum
_$correctRecitationDtoMistakesInnerTypeEnum_PRONUNCIATION =
    const CorrectRecitationDtoMistakesInnerTypeEnum._('PRONUNCIATION');
const CorrectRecitationDtoMistakesInnerTypeEnum
_$correctRecitationDtoMistakesInnerTypeEnum_HESITATION =
    const CorrectRecitationDtoMistakesInnerTypeEnum._('HESITATION');
const CorrectRecitationDtoMistakesInnerTypeEnum
_$correctRecitationDtoMistakesInnerTypeEnum_TAJWEED =
    const CorrectRecitationDtoMistakesInnerTypeEnum._('TAJWEED');
const CorrectRecitationDtoMistakesInnerTypeEnum
_$correctRecitationDtoMistakesInnerTypeEnum_PROMPTED =
    const CorrectRecitationDtoMistakesInnerTypeEnum._('PROMPTED');

CorrectRecitationDtoMistakesInnerTypeEnum
_$correctRecitationDtoMistakesInnerTypeEnumValueOf(String name) {
  switch (name) {
    case 'FORGOT':
      return _$correctRecitationDtoMistakesInnerTypeEnum_FORGOT;
    case 'DIACRITICS':
      return _$correctRecitationDtoMistakesInnerTypeEnum_DIACRITICS;
    case 'PRONUNCIATION':
      return _$correctRecitationDtoMistakesInnerTypeEnum_PRONUNCIATION;
    case 'HESITATION':
      return _$correctRecitationDtoMistakesInnerTypeEnum_HESITATION;
    case 'TAJWEED':
      return _$correctRecitationDtoMistakesInnerTypeEnum_TAJWEED;
    case 'PROMPTED':
      return _$correctRecitationDtoMistakesInnerTypeEnum_PROMPTED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CorrectRecitationDtoMistakesInnerTypeEnum>
_$correctRecitationDtoMistakesInnerTypeEnumValues =
    BuiltSet<CorrectRecitationDtoMistakesInnerTypeEnum>(
      const <CorrectRecitationDtoMistakesInnerTypeEnum>[
        _$correctRecitationDtoMistakesInnerTypeEnum_FORGOT,
        _$correctRecitationDtoMistakesInnerTypeEnum_DIACRITICS,
        _$correctRecitationDtoMistakesInnerTypeEnum_PRONUNCIATION,
        _$correctRecitationDtoMistakesInnerTypeEnum_HESITATION,
        _$correctRecitationDtoMistakesInnerTypeEnum_TAJWEED,
        _$correctRecitationDtoMistakesInnerTypeEnum_PROMPTED,
      ],
    );

Serializer<CorrectRecitationDtoMistakesInnerTypeEnum>
_$correctRecitationDtoMistakesInnerTypeEnumSerializer =
    _$CorrectRecitationDtoMistakesInnerTypeEnumSerializer();

class _$CorrectRecitationDtoMistakesInnerTypeEnumSerializer
    implements PrimitiveSerializer<CorrectRecitationDtoMistakesInnerTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'FORGOT': 'FORGOT',
    'DIACRITICS': 'DIACRITICS',
    'PRONUNCIATION': 'PRONUNCIATION',
    'HESITATION': 'HESITATION',
    'TAJWEED': 'TAJWEED',
    'PROMPTED': 'PROMPTED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'FORGOT': 'FORGOT',
    'DIACRITICS': 'DIACRITICS',
    'PRONUNCIATION': 'PRONUNCIATION',
    'HESITATION': 'HESITATION',
    'TAJWEED': 'TAJWEED',
    'PROMPTED': 'PROMPTED',
  };

  @override
  final Iterable<Type> types = const <Type>[
    CorrectRecitationDtoMistakesInnerTypeEnum,
  ];
  @override
  final String wireName = 'CorrectRecitationDtoMistakesInnerTypeEnum';

  @override
  Object serialize(
    Serializers serializers,
    CorrectRecitationDtoMistakesInnerTypeEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  CorrectRecitationDtoMistakesInnerTypeEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => CorrectRecitationDtoMistakesInnerTypeEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$CorrectRecitationDtoMistakesInner
    extends CorrectRecitationDtoMistakesInner {
  @override
  final int surah;
  @override
  final int ayah;
  @override
  final int word;
  @override
  final CorrectRecitationDtoMistakesInnerTypeEnum type;

  factory _$CorrectRecitationDtoMistakesInner([
    void Function(CorrectRecitationDtoMistakesInnerBuilder)? updates,
  ]) => (CorrectRecitationDtoMistakesInnerBuilder()..update(updates))._build();

  _$CorrectRecitationDtoMistakesInner._({
    required this.surah,
    required this.ayah,
    required this.word,
    required this.type,
  }) : super._();
  @override
  CorrectRecitationDtoMistakesInner rebuild(
    void Function(CorrectRecitationDtoMistakesInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  CorrectRecitationDtoMistakesInnerBuilder toBuilder() =>
      CorrectRecitationDtoMistakesInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CorrectRecitationDtoMistakesInner &&
        surah == other.surah &&
        ayah == other.ayah &&
        word == other.word &&
        type == other.type;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, surah.hashCode);
    _$hash = $jc(_$hash, ayah.hashCode);
    _$hash = $jc(_$hash, word.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CorrectRecitationDtoMistakesInner')
          ..add('surah', surah)
          ..add('ayah', ayah)
          ..add('word', word)
          ..add('type', type))
        .toString();
  }
}

class CorrectRecitationDtoMistakesInnerBuilder
    implements
        Builder<
          CorrectRecitationDtoMistakesInner,
          CorrectRecitationDtoMistakesInnerBuilder
        > {
  _$CorrectRecitationDtoMistakesInner? _$v;

  int? _surah;
  int? get surah => _$this._surah;
  set surah(int? surah) => _$this._surah = surah;

  int? _ayah;
  int? get ayah => _$this._ayah;
  set ayah(int? ayah) => _$this._ayah = ayah;

  int? _word;
  int? get word => _$this._word;
  set word(int? word) => _$this._word = word;

  CorrectRecitationDtoMistakesInnerTypeEnum? _type;
  CorrectRecitationDtoMistakesInnerTypeEnum? get type => _$this._type;
  set type(CorrectRecitationDtoMistakesInnerTypeEnum? type) =>
      _$this._type = type;

  CorrectRecitationDtoMistakesInnerBuilder() {
    CorrectRecitationDtoMistakesInner._defaults(this);
  }

  CorrectRecitationDtoMistakesInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _surah = $v.surah;
      _ayah = $v.ayah;
      _word = $v.word;
      _type = $v.type;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CorrectRecitationDtoMistakesInner other) {
    _$v = other as _$CorrectRecitationDtoMistakesInner;
  }

  @override
  void update(
    void Function(CorrectRecitationDtoMistakesInnerBuilder)? updates,
  ) {
    if (updates != null) updates(this);
  }

  @override
  CorrectRecitationDtoMistakesInner build() => _build();

  _$CorrectRecitationDtoMistakesInner _build() {
    final _$result =
        _$v ??
        _$CorrectRecitationDtoMistakesInner._(
          surah: BuiltValueNullFieldError.checkNotNull(
            surah,
            r'CorrectRecitationDtoMistakesInner',
            'surah',
          ),
          ayah: BuiltValueNullFieldError.checkNotNull(
            ayah,
            r'CorrectRecitationDtoMistakesInner',
            'ayah',
          ),
          word: BuiltValueNullFieldError.checkNotNull(
            word,
            r'CorrectRecitationDtoMistakesInner',
            'word',
          ),
          type: BuiltValueNullFieldError.checkNotNull(
            type,
            r'CorrectRecitationDtoMistakesInner',
            'type',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
