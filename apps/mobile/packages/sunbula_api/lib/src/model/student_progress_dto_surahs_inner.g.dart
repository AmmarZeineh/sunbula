// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_progress_dto_surahs_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const StudentProgressDtoSurahsInnerStatusEnum
_$studentProgressDtoSurahsInnerStatusEnum_FULL =
    const StudentProgressDtoSurahsInnerStatusEnum._('FULL');
const StudentProgressDtoSurahsInnerStatusEnum
_$studentProgressDtoSurahsInnerStatusEnum_PARTIAL =
    const StudentProgressDtoSurahsInnerStatusEnum._('PARTIAL');
const StudentProgressDtoSurahsInnerStatusEnum
_$studentProgressDtoSurahsInnerStatusEnum_NONE =
    const StudentProgressDtoSurahsInnerStatusEnum._('NONE');

StudentProgressDtoSurahsInnerStatusEnum
_$studentProgressDtoSurahsInnerStatusEnumValueOf(String name) {
  switch (name) {
    case 'FULL':
      return _$studentProgressDtoSurahsInnerStatusEnum_FULL;
    case 'PARTIAL':
      return _$studentProgressDtoSurahsInnerStatusEnum_PARTIAL;
    case 'NONE':
      return _$studentProgressDtoSurahsInnerStatusEnum_NONE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentProgressDtoSurahsInnerStatusEnum>
_$studentProgressDtoSurahsInnerStatusEnumValues =
    BuiltSet<StudentProgressDtoSurahsInnerStatusEnum>(
      const <StudentProgressDtoSurahsInnerStatusEnum>[
        _$studentProgressDtoSurahsInnerStatusEnum_FULL,
        _$studentProgressDtoSurahsInnerStatusEnum_PARTIAL,
        _$studentProgressDtoSurahsInnerStatusEnum_NONE,
      ],
    );

Serializer<StudentProgressDtoSurahsInnerStatusEnum>
_$studentProgressDtoSurahsInnerStatusEnumSerializer =
    _$StudentProgressDtoSurahsInnerStatusEnumSerializer();

class _$StudentProgressDtoSurahsInnerStatusEnumSerializer
    implements PrimitiveSerializer<StudentProgressDtoSurahsInnerStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'FULL': 'FULL',
    'PARTIAL': 'PARTIAL',
    'NONE': 'NONE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'FULL': 'FULL',
    'PARTIAL': 'PARTIAL',
    'NONE': 'NONE',
  };

  @override
  final Iterable<Type> types = const <Type>[
    StudentProgressDtoSurahsInnerStatusEnum,
  ];
  @override
  final String wireName = 'StudentProgressDtoSurahsInnerStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    StudentProgressDtoSurahsInnerStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  StudentProgressDtoSurahsInnerStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => StudentProgressDtoSurahsInnerStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$StudentProgressDtoSurahsInner extends StudentProgressDtoSurahsInner {
  @override
  final int surah;
  @override
  final StudentProgressDtoSurahsInnerStatusEnum status;

  factory _$StudentProgressDtoSurahsInner([
    void Function(StudentProgressDtoSurahsInnerBuilder)? updates,
  ]) => (StudentProgressDtoSurahsInnerBuilder()..update(updates))._build();

  _$StudentProgressDtoSurahsInner._({required this.surah, required this.status})
    : super._();
  @override
  StudentProgressDtoSurahsInner rebuild(
    void Function(StudentProgressDtoSurahsInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  StudentProgressDtoSurahsInnerBuilder toBuilder() =>
      StudentProgressDtoSurahsInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StudentProgressDtoSurahsInner &&
        surah == other.surah &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, surah.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StudentProgressDtoSurahsInner')
          ..add('surah', surah)
          ..add('status', status))
        .toString();
  }
}

class StudentProgressDtoSurahsInnerBuilder
    implements
        Builder<
          StudentProgressDtoSurahsInner,
          StudentProgressDtoSurahsInnerBuilder
        > {
  _$StudentProgressDtoSurahsInner? _$v;

  int? _surah;
  int? get surah => _$this._surah;
  set surah(int? surah) => _$this._surah = surah;

  StudentProgressDtoSurahsInnerStatusEnum? _status;
  StudentProgressDtoSurahsInnerStatusEnum? get status => _$this._status;
  set status(StudentProgressDtoSurahsInnerStatusEnum? status) =>
      _$this._status = status;

  StudentProgressDtoSurahsInnerBuilder() {
    StudentProgressDtoSurahsInner._defaults(this);
  }

  StudentProgressDtoSurahsInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _surah = $v.surah;
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StudentProgressDtoSurahsInner other) {
    _$v = other as _$StudentProgressDtoSurahsInner;
  }

  @override
  void update(void Function(StudentProgressDtoSurahsInnerBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StudentProgressDtoSurahsInner build() => _build();

  _$StudentProgressDtoSurahsInner _build() {
    final _$result =
        _$v ??
        _$StudentProgressDtoSurahsInner._(
          surah: BuiltValueNullFieldError.checkNotNull(
            surah,
            r'StudentProgressDtoSurahsInner',
            'surah',
          ),
          status: BuiltValueNullFieldError.checkNotNull(
            status,
            r'StudentProgressDtoSurahsInner',
            'status',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
