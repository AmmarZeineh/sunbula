// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recitation_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RecitationDtoGradeEnum _$recitationDtoGradeEnum_EXCELLENT =
    const RecitationDtoGradeEnum._('EXCELLENT');
const RecitationDtoGradeEnum _$recitationDtoGradeEnum_VERY_GOOD =
    const RecitationDtoGradeEnum._('VERY_GOOD');
const RecitationDtoGradeEnum _$recitationDtoGradeEnum_GOOD =
    const RecitationDtoGradeEnum._('GOOD');
const RecitationDtoGradeEnum _$recitationDtoGradeEnum_REPEAT =
    const RecitationDtoGradeEnum._('REPEAT');

RecitationDtoGradeEnum _$recitationDtoGradeEnumValueOf(String name) {
  switch (name) {
    case 'EXCELLENT':
      return _$recitationDtoGradeEnum_EXCELLENT;
    case 'VERY_GOOD':
      return _$recitationDtoGradeEnum_VERY_GOOD;
    case 'GOOD':
      return _$recitationDtoGradeEnum_GOOD;
    case 'REPEAT':
      return _$recitationDtoGradeEnum_REPEAT;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RecitationDtoGradeEnum> _$recitationDtoGradeEnumValues =
    BuiltSet<RecitationDtoGradeEnum>(const <RecitationDtoGradeEnum>[
      _$recitationDtoGradeEnum_EXCELLENT,
      _$recitationDtoGradeEnum_VERY_GOOD,
      _$recitationDtoGradeEnum_GOOD,
      _$recitationDtoGradeEnum_REPEAT,
    ]);

Serializer<RecitationDtoGradeEnum> _$recitationDtoGradeEnumSerializer =
    _$RecitationDtoGradeEnumSerializer();

class _$RecitationDtoGradeEnumSerializer
    implements PrimitiveSerializer<RecitationDtoGradeEnum> {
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
  final Iterable<Type> types = const <Type>[RecitationDtoGradeEnum];
  @override
  final String wireName = 'RecitationDtoGradeEnum';

  @override
  Object serialize(
    Serializers serializers,
    RecitationDtoGradeEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  RecitationDtoGradeEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => RecitationDtoGradeEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$RecitationDto extends RecitationDto {
  @override
  final String id;
  @override
  final String studentId;
  @override
  final String circleId;
  @override
  final String mosqueId;
  @override
  final String? sessionId;
  @override
  final CorrectRecitationDtoFrom from;
  @override
  final CorrectRecitationDtoFrom to;
  @override
  final RecitationDtoGradeEnum grade;
  @override
  final String? note;
  @override
  final BuiltList<CorrectRecitationDtoMistakesInner> mistakes;
  @override
  final BuiltList<int> pages;
  @override
  final String recordedBy;
  @override
  final String recordedAt;
  @override
  final String updatedAt;

  factory _$RecitationDto([void Function(RecitationDtoBuilder)? updates]) =>
      (RecitationDtoBuilder()..update(updates))._build();

  _$RecitationDto._({
    required this.id,
    required this.studentId,
    required this.circleId,
    required this.mosqueId,
    this.sessionId,
    required this.from,
    required this.to,
    required this.grade,
    this.note,
    required this.mistakes,
    required this.pages,
    required this.recordedBy,
    required this.recordedAt,
    required this.updatedAt,
  }) : super._();
  @override
  RecitationDto rebuild(void Function(RecitationDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecitationDtoBuilder toBuilder() => RecitationDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecitationDto &&
        id == other.id &&
        studentId == other.studentId &&
        circleId == other.circleId &&
        mosqueId == other.mosqueId &&
        sessionId == other.sessionId &&
        from == other.from &&
        to == other.to &&
        grade == other.grade &&
        note == other.note &&
        mistakes == other.mistakes &&
        pages == other.pages &&
        recordedBy == other.recordedBy &&
        recordedAt == other.recordedAt &&
        updatedAt == other.updatedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jc(_$hash, circleId.hashCode);
    _$hash = $jc(_$hash, mosqueId.hashCode);
    _$hash = $jc(_$hash, sessionId.hashCode);
    _$hash = $jc(_$hash, from.hashCode);
    _$hash = $jc(_$hash, to.hashCode);
    _$hash = $jc(_$hash, grade.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, mistakes.hashCode);
    _$hash = $jc(_$hash, pages.hashCode);
    _$hash = $jc(_$hash, recordedBy.hashCode);
    _$hash = $jc(_$hash, recordedAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecitationDto')
          ..add('id', id)
          ..add('studentId', studentId)
          ..add('circleId', circleId)
          ..add('mosqueId', mosqueId)
          ..add('sessionId', sessionId)
          ..add('from', from)
          ..add('to', to)
          ..add('grade', grade)
          ..add('note', note)
          ..add('mistakes', mistakes)
          ..add('pages', pages)
          ..add('recordedBy', recordedBy)
          ..add('recordedAt', recordedAt)
          ..add('updatedAt', updatedAt))
        .toString();
  }
}

class RecitationDtoBuilder
    implements Builder<RecitationDto, RecitationDtoBuilder> {
  _$RecitationDto? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  String? _circleId;
  String? get circleId => _$this._circleId;
  set circleId(String? circleId) => _$this._circleId = circleId;

  String? _mosqueId;
  String? get mosqueId => _$this._mosqueId;
  set mosqueId(String? mosqueId) => _$this._mosqueId = mosqueId;

  String? _sessionId;
  String? get sessionId => _$this._sessionId;
  set sessionId(String? sessionId) => _$this._sessionId = sessionId;

  CorrectRecitationDtoFromBuilder? _from;
  CorrectRecitationDtoFromBuilder get from =>
      _$this._from ??= CorrectRecitationDtoFromBuilder();
  set from(CorrectRecitationDtoFromBuilder? from) => _$this._from = from;

  CorrectRecitationDtoFromBuilder? _to;
  CorrectRecitationDtoFromBuilder get to =>
      _$this._to ??= CorrectRecitationDtoFromBuilder();
  set to(CorrectRecitationDtoFromBuilder? to) => _$this._to = to;

  RecitationDtoGradeEnum? _grade;
  RecitationDtoGradeEnum? get grade => _$this._grade;
  set grade(RecitationDtoGradeEnum? grade) => _$this._grade = grade;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  ListBuilder<CorrectRecitationDtoMistakesInner>? _mistakes;
  ListBuilder<CorrectRecitationDtoMistakesInner> get mistakes =>
      _$this._mistakes ??= ListBuilder<CorrectRecitationDtoMistakesInner>();
  set mistakes(ListBuilder<CorrectRecitationDtoMistakesInner>? mistakes) =>
      _$this._mistakes = mistakes;

  ListBuilder<int>? _pages;
  ListBuilder<int> get pages => _$this._pages ??= ListBuilder<int>();
  set pages(ListBuilder<int>? pages) => _$this._pages = pages;

  String? _recordedBy;
  String? get recordedBy => _$this._recordedBy;
  set recordedBy(String? recordedBy) => _$this._recordedBy = recordedBy;

  String? _recordedAt;
  String? get recordedAt => _$this._recordedAt;
  set recordedAt(String? recordedAt) => _$this._recordedAt = recordedAt;

  String? _updatedAt;
  String? get updatedAt => _$this._updatedAt;
  set updatedAt(String? updatedAt) => _$this._updatedAt = updatedAt;

  RecitationDtoBuilder() {
    RecitationDto._defaults(this);
  }

  RecitationDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _studentId = $v.studentId;
      _circleId = $v.circleId;
      _mosqueId = $v.mosqueId;
      _sessionId = $v.sessionId;
      _from = $v.from.toBuilder();
      _to = $v.to.toBuilder();
      _grade = $v.grade;
      _note = $v.note;
      _mistakes = $v.mistakes.toBuilder();
      _pages = $v.pages.toBuilder();
      _recordedBy = $v.recordedBy;
      _recordedAt = $v.recordedAt;
      _updatedAt = $v.updatedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecitationDto other) {
    _$v = other as _$RecitationDto;
  }

  @override
  void update(void Function(RecitationDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecitationDto build() => _build();

  _$RecitationDto _build() {
    _$RecitationDto _$result;
    try {
      _$result =
          _$v ??
          _$RecitationDto._(
            id: BuiltValueNullFieldError.checkNotNull(
              id,
              r'RecitationDto',
              'id',
            ),
            studentId: BuiltValueNullFieldError.checkNotNull(
              studentId,
              r'RecitationDto',
              'studentId',
            ),
            circleId: BuiltValueNullFieldError.checkNotNull(
              circleId,
              r'RecitationDto',
              'circleId',
            ),
            mosqueId: BuiltValueNullFieldError.checkNotNull(
              mosqueId,
              r'RecitationDto',
              'mosqueId',
            ),
            sessionId: sessionId,
            from: from.build(),
            to: to.build(),
            grade: BuiltValueNullFieldError.checkNotNull(
              grade,
              r'RecitationDto',
              'grade',
            ),
            note: note,
            mistakes: mistakes.build(),
            pages: pages.build(),
            recordedBy: BuiltValueNullFieldError.checkNotNull(
              recordedBy,
              r'RecitationDto',
              'recordedBy',
            ),
            recordedAt: BuiltValueNullFieldError.checkNotNull(
              recordedAt,
              r'RecitationDto',
              'recordedAt',
            ),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
              updatedAt,
              r'RecitationDto',
              'updatedAt',
            ),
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
        _$failedField = 'pages';
        pages.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'RecitationDto',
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
