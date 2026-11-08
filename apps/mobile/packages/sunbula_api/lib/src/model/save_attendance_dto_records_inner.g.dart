// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_attendance_dto_records_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SaveAttendanceDtoRecordsInnerStatusEnum
_$saveAttendanceDtoRecordsInnerStatusEnum_PRESENT =
    const SaveAttendanceDtoRecordsInnerStatusEnum._('PRESENT');
const SaveAttendanceDtoRecordsInnerStatusEnum
_$saveAttendanceDtoRecordsInnerStatusEnum_ABSENT =
    const SaveAttendanceDtoRecordsInnerStatusEnum._('ABSENT');
const SaveAttendanceDtoRecordsInnerStatusEnum
_$saveAttendanceDtoRecordsInnerStatusEnum_LATE =
    const SaveAttendanceDtoRecordsInnerStatusEnum._('LATE');
const SaveAttendanceDtoRecordsInnerStatusEnum
_$saveAttendanceDtoRecordsInnerStatusEnum_EXCUSED =
    const SaveAttendanceDtoRecordsInnerStatusEnum._('EXCUSED');

SaveAttendanceDtoRecordsInnerStatusEnum
_$saveAttendanceDtoRecordsInnerStatusEnumValueOf(String name) {
  switch (name) {
    case 'PRESENT':
      return _$saveAttendanceDtoRecordsInnerStatusEnum_PRESENT;
    case 'ABSENT':
      return _$saveAttendanceDtoRecordsInnerStatusEnum_ABSENT;
    case 'LATE':
      return _$saveAttendanceDtoRecordsInnerStatusEnum_LATE;
    case 'EXCUSED':
      return _$saveAttendanceDtoRecordsInnerStatusEnum_EXCUSED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SaveAttendanceDtoRecordsInnerStatusEnum>
_$saveAttendanceDtoRecordsInnerStatusEnumValues =
    BuiltSet<SaveAttendanceDtoRecordsInnerStatusEnum>(
      const <SaveAttendanceDtoRecordsInnerStatusEnum>[
        _$saveAttendanceDtoRecordsInnerStatusEnum_PRESENT,
        _$saveAttendanceDtoRecordsInnerStatusEnum_ABSENT,
        _$saveAttendanceDtoRecordsInnerStatusEnum_LATE,
        _$saveAttendanceDtoRecordsInnerStatusEnum_EXCUSED,
      ],
    );

Serializer<SaveAttendanceDtoRecordsInnerStatusEnum>
_$saveAttendanceDtoRecordsInnerStatusEnumSerializer =
    _$SaveAttendanceDtoRecordsInnerStatusEnumSerializer();

class _$SaveAttendanceDtoRecordsInnerStatusEnumSerializer
    implements PrimitiveSerializer<SaveAttendanceDtoRecordsInnerStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'PRESENT': 'PRESENT',
    'ABSENT': 'ABSENT',
    'LATE': 'LATE',
    'EXCUSED': 'EXCUSED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'PRESENT': 'PRESENT',
    'ABSENT': 'ABSENT',
    'LATE': 'LATE',
    'EXCUSED': 'EXCUSED',
  };

  @override
  final Iterable<Type> types = const <Type>[
    SaveAttendanceDtoRecordsInnerStatusEnum,
  ];
  @override
  final String wireName = 'SaveAttendanceDtoRecordsInnerStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    SaveAttendanceDtoRecordsInnerStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  SaveAttendanceDtoRecordsInnerStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => SaveAttendanceDtoRecordsInnerStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$SaveAttendanceDtoRecordsInner extends SaveAttendanceDtoRecordsInner {
  @override
  final String studentId;
  @override
  final SaveAttendanceDtoRecordsInnerStatusEnum status;

  factory _$SaveAttendanceDtoRecordsInner([
    void Function(SaveAttendanceDtoRecordsInnerBuilder)? updates,
  ]) => (SaveAttendanceDtoRecordsInnerBuilder()..update(updates))._build();

  _$SaveAttendanceDtoRecordsInner._({
    required this.studentId,
    required this.status,
  }) : super._();
  @override
  SaveAttendanceDtoRecordsInner rebuild(
    void Function(SaveAttendanceDtoRecordsInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  SaveAttendanceDtoRecordsInnerBuilder toBuilder() =>
      SaveAttendanceDtoRecordsInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SaveAttendanceDtoRecordsInner &&
        studentId == other.studentId &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SaveAttendanceDtoRecordsInner')
          ..add('studentId', studentId)
          ..add('status', status))
        .toString();
  }
}

class SaveAttendanceDtoRecordsInnerBuilder
    implements
        Builder<
          SaveAttendanceDtoRecordsInner,
          SaveAttendanceDtoRecordsInnerBuilder
        > {
  _$SaveAttendanceDtoRecordsInner? _$v;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  SaveAttendanceDtoRecordsInnerStatusEnum? _status;
  SaveAttendanceDtoRecordsInnerStatusEnum? get status => _$this._status;
  set status(SaveAttendanceDtoRecordsInnerStatusEnum? status) =>
      _$this._status = status;

  SaveAttendanceDtoRecordsInnerBuilder() {
    SaveAttendanceDtoRecordsInner._defaults(this);
  }

  SaveAttendanceDtoRecordsInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _studentId = $v.studentId;
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SaveAttendanceDtoRecordsInner other) {
    _$v = other as _$SaveAttendanceDtoRecordsInner;
  }

  @override
  void update(void Function(SaveAttendanceDtoRecordsInnerBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SaveAttendanceDtoRecordsInner build() => _build();

  _$SaveAttendanceDtoRecordsInner _build() {
    final _$result =
        _$v ??
        _$SaveAttendanceDtoRecordsInner._(
          studentId: BuiltValueNullFieldError.checkNotNull(
            studentId,
            r'SaveAttendanceDtoRecordsInner',
            'studentId',
          ),
          status: BuiltValueNullFieldError.checkNotNull(
            status,
            r'SaveAttendanceDtoRecordsInner',
            'status',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
