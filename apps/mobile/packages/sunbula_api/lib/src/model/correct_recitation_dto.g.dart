// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'correct_recitation_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CorrectRecitationDtoGradeEnum _$correctRecitationDtoGradeEnum_EXCELLENT =
    const CorrectRecitationDtoGradeEnum._('EXCELLENT');
const CorrectRecitationDtoGradeEnum _$correctRecitationDtoGradeEnum_VERY_GOOD =
    const CorrectRecitationDtoGradeEnum._('VERY_GOOD');
const CorrectRecitationDtoGradeEnum _$correctRecitationDtoGradeEnum_GOOD =
    const CorrectRecitationDtoGradeEnum._('GOOD');
const CorrectRecitationDtoGradeEnum _$correctRecitationDtoGradeEnum_REPEAT =
    const CorrectRecitationDtoGradeEnum._('REPEAT');

CorrectRecitationDtoGradeEnum _$correctRecitationDtoGradeEnumValueOf(
  String name,
) {
  switch (name) {
    case 'EXCELLENT':
      return _$correctRecitationDtoGradeEnum_EXCELLENT;
    case 'VERY_GOOD':
      return _$correctRecitationDtoGradeEnum_VERY_GOOD;
    case 'GOOD':
      return _$correctRecitationDtoGradeEnum_GOOD;
    case 'REPEAT':
      return _$correctRecitationDtoGradeEnum_REPEAT;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CorrectRecitationDtoGradeEnum>
_$correctRecitationDtoGradeEnumValues = BuiltSet<CorrectRecitationDtoGradeEnum>(
  const <CorrectRecitationDtoGradeEnum>[
    _$correctRecitationDtoGradeEnum_EXCELLENT,
    _$correctRecitationDtoGradeEnum_VERY_GOOD,
    _$correctRecitationDtoGradeEnum_GOOD,
    _$correctRecitationDtoGradeEnum_REPEAT,
  ],
);

Serializer<CorrectRecitationDtoGradeEnum>
_$correctRecitationDtoGradeEnumSerializer =
    _$CorrectRecitationDtoGradeEnumSerializer();

class _$CorrectRecitationDtoGradeEnumSerializer
    implements PrimitiveSerializer<CorrectRecitationDtoGradeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'EXCELLENT': 'EXCELLENT',
    'VERY_GOOD': 'VERY_GOOD',
    'GOOD': 'GOOD',
    'REPEAT': 'REPEAT',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'EXCELLENT': 'EXCELLENT',
    'VERY_GOOD': 'VERY_GOOD',
    'GOOD': 'GOOD',
    'REPEAT': 'REPEAT',
  };

  @override
  final Iterable<Type> types = const <Type>[CorrectRecitationDtoGradeEnum];
  @override
  final String wireName = 'CorrectRecitationDtoGradeEnum';

  @override
  Object serialize(
    Serializers serializers,
    CorrectRecitationDtoGradeEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  CorrectRecitationDtoGradeEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => CorrectRecitationDtoGradeEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$CorrectRecitationDto extends CorrectRecitationDto {
  @override
  final CorrectRecitationDtoFrom from;
  @override
  final CorrectRecitationDtoFrom to;
  @override
  final CorrectRecitationDtoGradeEnum grade;
  @override
  final String? note;
  @override
  final BuiltList<CorrectRecitationDtoMistakesInner> mistakes;

  factory _$CorrectRecitationDto([
    void Function(CorrectRecitationDtoBuilder)? updates,
  ]) => (CorrectRecitationDtoBuilder()..update(updates))._build();

  _$CorrectRecitationDto._({
    required this.from,
    required this.to,
    required this.grade,
    this.note,
    required this.mistakes,
  }) : super._();
  @override
  CorrectRecitationDto rebuild(
    void Function(CorrectRecitationDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  CorrectRecitationDtoBuilder toBuilder() =>
      CorrectRecitationDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CorrectRecitationDto &&
        from == other.from &&
        to == other.to &&
        grade == other.grade &&
        note == other.note &&
        mistakes == other.mistakes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, from.hashCode);
    _$hash = $jc(_$hash, to.hashCode);
    _$hash = $jc(_$hash, grade.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, mistakes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CorrectRecitationDto')
          ..add('from', from)
          ..add('to', to)
          ..add('grade', grade)
          ..add('note', note)
          ..add('mistakes', mistakes))
        .toString();
  }
}

class CorrectRecitationDtoBuilder
    implements Builder<CorrectRecitationDto, CorrectRecitationDtoBuilder> {
  _$CorrectRecitationDto? _$v;

  CorrectRecitationDtoFromBuilder? _from;
  CorrectRecitationDtoFromBuilder get from =>
      _$this._from ??= CorrectRecitationDtoFromBuilder();
  set from(CorrectRecitationDtoFromBuilder? from) => _$this._from = from;

  CorrectRecitationDtoFromBuilder? _to;
  CorrectRecitationDtoFromBuilder get to =>
      _$this._to ??= CorrectRecitationDtoFromBuilder();
  set to(CorrectRecitationDtoFromBuilder? to) => _$this._to = to;

  CorrectRecitationDtoGradeEnum? _grade;
  CorrectRecitationDtoGradeEnum? get grade => _$this._grade;
  set grade(CorrectRecitationDtoGradeEnum? grade) => _$this._grade = grade;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  ListBuilder<CorrectRecitationDtoMistakesInner>? _mistakes;
  ListBuilder<CorrectRecitationDtoMistakesInner> get mistakes =>
      _$this._mistakes ??= ListBuilder<CorrectRecitationDtoMistakesInner>();
  set mistakes(ListBuilder<CorrectRecitationDtoMistakesInner>? mistakes) =>
      _$this._mistakes = mistakes;

  CorrectRecitationDtoBuilder() {
    CorrectRecitationDto._defaults(this);
  }

  CorrectRecitationDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _from = $v.from.toBuilder();
      _to = $v.to.toBuilder();
      _grade = $v.grade;
      _note = $v.note;
      _mistakes = $v.mistakes.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CorrectRecitationDto other) {
    _$v = other as _$CorrectRecitationDto;
  }

  @override
  void update(void Function(CorrectRecitationDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CorrectRecitationDto build() => _build();

  _$CorrectRecitationDto _build() {
    _$CorrectRecitationDto _$result;
    try {
      _$result =
          _$v ??
          _$CorrectRecitationDto._(
            from: from.build(),
            to: to.build(),
            grade: BuiltValueNullFieldError.checkNotNull(
              grade,
              r'CorrectRecitationDto',
              'grade',
            ),
            note: note,
            mistakes: mistakes.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'from';
        from.build();
        _$failedField = 'to';
        to.build();

        _$failedField = 'mistakes';
        mistakes.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'CorrectRecitationDto',
          _$failedField,
          e.toString(),
        );
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
