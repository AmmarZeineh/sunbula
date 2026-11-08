// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submit_recitation_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SubmitRecitationDtoGradeEnum _$submitRecitationDtoGradeEnum_EXCELLENT =
    const SubmitRecitationDtoGradeEnum._('EXCELLENT');
const SubmitRecitationDtoGradeEnum _$submitRecitationDtoGradeEnum_VERY_GOOD =
    const SubmitRecitationDtoGradeEnum._('VERY_GOOD');
const SubmitRecitationDtoGradeEnum _$submitRecitationDtoGradeEnum_GOOD =
    const SubmitRecitationDtoGradeEnum._('GOOD');
const SubmitRecitationDtoGradeEnum _$submitRecitationDtoGradeEnum_REPEAT =
    const SubmitRecitationDtoGradeEnum._('REPEAT');

SubmitRecitationDtoGradeEnum _$submitRecitationDtoGradeEnumValueOf(
  String name,
) {
  switch (name) {
    case 'EXCELLENT':
      return _$submitRecitationDtoGradeEnum_EXCELLENT;
    case 'VERY_GOOD':
      return _$submitRecitationDtoGradeEnum_VERY_GOOD;
    case 'GOOD':
      return _$submitRecitationDtoGradeEnum_GOOD;
    case 'REPEAT':
      return _$submitRecitationDtoGradeEnum_REPEAT;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SubmitRecitationDtoGradeEnum>
_$submitRecitationDtoGradeEnumValues =
    BuiltSet<SubmitRecitationDtoGradeEnum>(const <SubmitRecitationDtoGradeEnum>[
      _$submitRecitationDtoGradeEnum_EXCELLENT,
      _$submitRecitationDtoGradeEnum_VERY_GOOD,
      _$submitRecitationDtoGradeEnum_GOOD,
      _$submitRecitationDtoGradeEnum_REPEAT,
    ]);

Serializer<SubmitRecitationDtoGradeEnum>
_$submitRecitationDtoGradeEnumSerializer =
    _$SubmitRecitationDtoGradeEnumSerializer();

class _$SubmitRecitationDtoGradeEnumSerializer
    implements PrimitiveSerializer<SubmitRecitationDtoGradeEnum> {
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
  final Iterable<Type> types = const <Type>[SubmitRecitationDtoGradeEnum];
  @override
  final String wireName = 'SubmitRecitationDtoGradeEnum';

  @override
  Object serialize(
    Serializers serializers,
    SubmitRecitationDtoGradeEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  SubmitRecitationDtoGradeEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => SubmitRecitationDtoGradeEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$SubmitRecitationDto extends SubmitRecitationDto {
  @override
  final CorrectRecitationDtoFrom from;
  @override
  final CorrectRecitationDtoFrom to;
  @override
  final SubmitRecitationDtoGradeEnum grade;
  @override
  final String? note;
  @override
  final BuiltList<CorrectRecitationDtoMistakesInner> mistakes;
  @override
  final String idempotencyKey;
  @override
  final String? sessionId;
  @override
  final String? sessionDate;
  @override
  final DateTime? recordedAt;

  factory _$SubmitRecitationDto([
    void Function(SubmitRecitationDtoBuilder)? updates,
  ]) => (SubmitRecitationDtoBuilder()..update(updates))._build();

  _$SubmitRecitationDto._({
    required this.from,
    required this.to,
    required this.grade,
    this.note,
    required this.mistakes,
    required this.idempotencyKey,
    this.sessionId,
    this.sessionDate,
    this.recordedAt,
  }) : super._();
  @override
  SubmitRecitationDto rebuild(
    void Function(SubmitRecitationDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  SubmitRecitationDtoBuilder toBuilder() =>
      SubmitRecitationDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SubmitRecitationDto &&
        from == other.from &&
        to == other.to &&
        grade == other.grade &&
        note == other.note &&
        mistakes == other.mistakes &&
        idempotencyKey == other.idempotencyKey &&
        sessionId == other.sessionId &&
        sessionDate == other.sessionDate &&
        recordedAt == other.recordedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, from.hashCode);
    _$hash = $jc(_$hash, to.hashCode);
    _$hash = $jc(_$hash, grade.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, mistakes.hashCode);
    _$hash = $jc(_$hash, idempotencyKey.hashCode);
    _$hash = $jc(_$hash, sessionId.hashCode);
    _$hash = $jc(_$hash, sessionDate.hashCode);
    _$hash = $jc(_$hash, recordedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SubmitRecitationDto')
          ..add('from', from)
          ..add('to', to)
          ..add('grade', grade)
          ..add('note', note)
          ..add('mistakes', mistakes)
          ..add('idempotencyKey', idempotencyKey)
          ..add('sessionId', sessionId)
          ..add('sessionDate', sessionDate)
          ..add('recordedAt', recordedAt))
        .toString();
  }
}

class SubmitRecitationDtoBuilder
    implements Builder<SubmitRecitationDto, SubmitRecitationDtoBuilder> {
  _$SubmitRecitationDto? _$v;

  CorrectRecitationDtoFromBuilder? _from;
  CorrectRecitationDtoFromBuilder get from =>
      _$this._from ??= CorrectRecitationDtoFromBuilder();
  set from(CorrectRecitationDtoFromBuilder? from) => _$this._from = from;

  CorrectRecitationDtoFromBuilder? _to;
  CorrectRecitationDtoFromBuilder get to =>
      _$this._to ??= CorrectRecitationDtoFromBuilder();
  set to(CorrectRecitationDtoFromBuilder? to) => _$this._to = to;

  SubmitRecitationDtoGradeEnum? _grade;
  SubmitRecitationDtoGradeEnum? get grade => _$this._grade;
  set grade(SubmitRecitationDtoGradeEnum? grade) => _$this._grade = grade;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  ListBuilder<CorrectRecitationDtoMistakesInner>? _mistakes;
  ListBuilder<CorrectRecitationDtoMistakesInner> get mistakes =>
      _$this._mistakes ??= ListBuilder<CorrectRecitationDtoMistakesInner>();
  set mistakes(ListBuilder<CorrectRecitationDtoMistakesInner>? mistakes) =>
      _$this._mistakes = mistakes;

  String? _idempotencyKey;
  String? get idempotencyKey => _$this._idempotencyKey;
  set idempotencyKey(String? idempotencyKey) =>
      _$this._idempotencyKey = idempotencyKey;

  String? _sessionId;
  String? get sessionId => _$this._sessionId;
  set sessionId(String? sessionId) => _$this._sessionId = sessionId;

  String? _sessionDate;
  String? get sessionDate => _$this._sessionDate;
  set sessionDate(String? sessionDate) => _$this._sessionDate = sessionDate;

  DateTime? _recordedAt;
  DateTime? get recordedAt => _$this._recordedAt;
  set recordedAt(DateTime? recordedAt) => _$this._recordedAt = recordedAt;

  SubmitRecitationDtoBuilder() {
    SubmitRecitationDto._defaults(this);
  }

  SubmitRecitationDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _from = $v.from.toBuilder();
      _to = $v.to.toBuilder();
      _grade = $v.grade;
      _note = $v.note;
      _mistakes = $v.mistakes.toBuilder();
      _idempotencyKey = $v.idempotencyKey;
      _sessionId = $v.sessionId;
      _sessionDate = $v.sessionDate;
      _recordedAt = $v.recordedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SubmitRecitationDto other) {
    _$v = other as _$SubmitRecitationDto;
  }

  @override
  void update(void Function(SubmitRecitationDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SubmitRecitationDto build() => _build();

  _$SubmitRecitationDto _build() {
    _$SubmitRecitationDto _$result;
    try {
      _$result =
          _$v ??
          _$SubmitRecitationDto._(
            from: from.build(),
            to: to.build(),
            grade: BuiltValueNullFieldError.checkNotNull(
              grade,
              r'SubmitRecitationDto',
              'grade',
            ),
            note: note,
            mistakes: mistakes.build(),
            idempotencyKey: BuiltValueNullFieldError.checkNotNull(
              idempotencyKey,
              r'SubmitRecitationDto',
              'idempotencyKey',
            ),
            sessionId: sessionId,
            sessionDate: sessionDate,
            recordedAt: recordedAt,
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
          r'SubmitRecitationDto',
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
