// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_attendance_response_dto_records_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SaveAttendanceResponseDtoRecordsInnerStatusEnum
_$saveAttendanceResponseDtoRecordsInnerStatusEnum_PRESENT =
    const SaveAttendanceResponseDtoRecordsInnerStatusEnum._('PRESENT');
const SaveAttendanceResponseDtoRecordsInnerStatusEnum
_$saveAttendanceResponseDtoRecordsInnerStatusEnum_ABSENT =
    const SaveAttendanceResponseDtoRecordsInnerStatusEnum._('ABSENT');
const SaveAttendanceResponseDtoRecordsInnerStatusEnum
_$saveAttendanceResponseDtoRecordsInnerStatusEnum_LATE =
    const SaveAttendanceResponseDtoRecordsInnerStatusEnum._('LATE');
const SaveAttendanceResponseDtoRecordsInnerStatusEnum
_$saveAttendanceResponseDtoRecordsInnerStatusEnum_EXCUSED =
    const SaveAttendanceResponseDtoRecordsInnerStatusEnum._('EXCUSED');

SaveAttendanceResponseDtoRecordsInnerStatusEnum
_$saveAttendanceResponseDtoRecordsInnerStatusEnumValueOf(String name) {
  switch (name) {
    case 'PRESENT':
      return _$saveAttendanceResponseDtoRecordsInnerStatusEnum_PRESENT;
    case 'ABSENT':
      return _$saveAttendanceResponseDtoRecordsInnerStatusEnum_ABSENT;
    case 'LATE':
      return _$saveAttendanceResponseDtoRecordsInnerStatusEnum_LATE;
    case 'EXCUSED':
      return _$saveAttendanceResponseDtoRecordsInnerStatusEnum_EXCUSED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SaveAttendanceResponseDtoRecordsInnerStatusEnum>
_$saveAttendanceResponseDtoRecordsInnerStatusEnumValues =
    BuiltSet<SaveAttendanceResponseDtoRecordsInnerStatusEnum>(
      const <SaveAttendanceResponseDtoRecordsInnerStatusEnum>[
        _$saveAttendanceResponseDtoRecordsInnerStatusEnum_PRESENT,
        _$saveAttendanceResponseDtoRecordsInnerStatusEnum_ABSENT,
        _$saveAttendanceResponseDtoRecordsInnerStatusEnum_LATE,
        _$saveAttendanceResponseDtoRecordsInnerStatusEnum_EXCUSED,
      ],
    );

Serializer<SaveAttendanceResponseDtoRecordsInnerStatusEnum>
_$saveAttendanceResponseDtoRecordsInnerStatusEnumSerializer =
    _$SaveAttendanceResponseDtoRecordsInnerStatusEnumSerializer();

class _$SaveAttendanceResponseDtoRecordsInnerStatusEnumSerializer
    implements
        PrimitiveSerializer<SaveAttendanceResponseDtoRecordsInnerStatusEnum> {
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
    SaveAttendanceResponseDtoRecordsInnerStatusEnum,
  ];
  @override
  final String wireName = 'SaveAttendanceResponseDtoRecordsInnerStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    SaveAttendanceResponseDtoRecordsInnerStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  SaveAttendanceResponseDtoRecordsInnerStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => SaveAttendanceResponseDtoRecordsInnerStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$SaveAttendanceResponseDtoRecordsInner
    extends SaveAttendanceResponseDtoRecordsInner {
  @override
  final String id;
  @override
  final String sessionId;
  @override
  final String studentId;
  @override
  final String mosqueId;
  @override
  final SaveAttendanceResponseDtoRecordsInnerStatusEnum status;
  @override
  final String recordedBy;
  @override
  final String recordedAt;
  @override
  final String updatedAt;

  factory _$SaveAttendanceResponseDtoRecordsInner([
    void Function(SaveAttendanceResponseDtoRecordsInnerBuilder)? updates,
  ]) => (SaveAttendanceResponseDtoRecordsInnerBuilder()..update(updates))
      ._build();

  _$SaveAttendanceResponseDtoRecordsInner._({
    required this.id,
    required this.sessionId,
    required this.studentId,
    required this.mosqueId,
    required this.status,
    required this.recordedBy,
    required this.recordedAt,
    required this.updatedAt,
  }) : super._();
  @override
  SaveAttendanceResponseDtoRecordsInner rebuild(
    void Function(SaveAttendanceResponseDtoRecordsInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  SaveAttendanceResponseDtoRecordsInnerBuilder toBuilder() =>
      SaveAttendanceResponseDtoRecordsInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SaveAttendanceResponseDtoRecordsInner &&
        id == other.id &&
        sessionId == other.sessionId &&
        studentId == other.studentId &&
        mosqueId == other.mosqueId &&
        status == other.status &&
        recordedBy == other.recordedBy &&
        recordedAt == other.recordedAt &&
        updatedAt == other.updatedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, sessionId.hashCode);
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jc(_$hash, mosqueId.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, recordedBy.hashCode);
    _$hash = $jc(_$hash, recordedAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
            r'SaveAttendanceResponseDtoRecordsInner',
          )
          ..add('id', id)
          ..add('sessionId', sessionId)
          ..add('studentId', studentId)
          ..add('mosqueId', mosqueId)
          ..add('status', status)
          ..add('recordedBy', recordedBy)
          ..add('recordedAt', recordedAt)
          ..add('updatedAt', updatedAt))
        .toString();
  }
}

class SaveAttendanceResponseDtoRecordsInnerBuilder
    implements
        Builder<
          SaveAttendanceResponseDtoRecordsInner,
          SaveAttendanceResponseDtoRecordsInnerBuilder
        > {
  _$SaveAttendanceResponseDtoRecordsInner? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _sessionId;
  String? get sessionId => _$this._sessionId;
  set sessionId(String? sessionId) => _$this._sessionId = sessionId;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  String? _mosqueId;
  String? get mosqueId => _$this._mosqueId;
  set mosqueId(String? mosqueId) => _$this._mosqueId = mosqueId;

  SaveAttendanceResponseDtoRecordsInnerStatusEnum? _status;
  SaveAttendanceResponseDtoRecordsInnerStatusEnum? get status => _$this._status;
  set status(SaveAttendanceResponseDtoRecordsInnerStatusEnum? status) =>
      _$this._status = status;

  String? _recordedBy;
  String? get recordedBy => _$this._recordedBy;
  set recordedBy(String? recordedBy) => _$this._recordedBy = recordedBy;

  String? _recordedAt;
  String? get recordedAt => _$this._recordedAt;
  set recordedAt(String? recordedAt) => _$this._recordedAt = recordedAt;

  String? _updatedAt;
  String? get updatedAt => _$this._updatedAt;
  set updatedAt(String? updatedAt) => _$this._updatedAt = updatedAt;

  SaveAttendanceResponseDtoRecordsInnerBuilder() {
    SaveAttendanceResponseDtoRecordsInner._defaults(this);
  }

  SaveAttendanceResponseDtoRecordsInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _sessionId = $v.sessionId;
      _studentId = $v.studentId;
      _mosqueId = $v.mosqueId;
      _status = $v.status;
      _recordedBy = $v.recordedBy;
      _recordedAt = $v.recordedAt;
      _updatedAt = $v.updatedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SaveAttendanceResponseDtoRecordsInner other) {
    _$v = other as _$SaveAttendanceResponseDtoRecordsInner;
  }

  @override
  void update(
    void Function(SaveAttendanceResponseDtoRecordsInnerBuilder)? updates,
  ) {
    if (updates != null) updates(this);
  }

  @override
  SaveAttendanceResponseDtoRecordsInner build() => _build();

  _$SaveAttendanceResponseDtoRecordsInner _build() {
    final _$result =
        _$v ??
        _$SaveAttendanceResponseDtoRecordsInner._(
          id: BuiltValueNullFieldError.checkNotNull(
            id,
            r'SaveAttendanceResponseDtoRecordsInner',
            'id',
          ),
          sessionId: BuiltValueNullFieldError.checkNotNull(
            sessionId,
            r'SaveAttendanceResponseDtoRecordsInner',
            'sessionId',
          ),
          studentId: BuiltValueNullFieldError.checkNotNull(
            studentId,
            r'SaveAttendanceResponseDtoRecordsInner',
            'studentId',
          ),
          mosqueId: BuiltValueNullFieldError.checkNotNull(
            mosqueId,
            r'SaveAttendanceResponseDtoRecordsInner',
            'mosqueId',
          ),
          status: BuiltValueNullFieldError.checkNotNull(
            status,
            r'SaveAttendanceResponseDtoRecordsInner',
            'status',
          ),
          recordedBy: BuiltValueNullFieldError.checkNotNull(
            recordedBy,
            r'SaveAttendanceResponseDtoRecordsInner',
            'recordedBy',
          ),
          recordedAt: BuiltValueNullFieldError.checkNotNull(
            recordedAt,
            r'SaveAttendanceResponseDtoRecordsInner',
            'recordedAt',
          ),
          updatedAt: BuiltValueNullFieldError.checkNotNull(
            updatedAt,
            r'SaveAttendanceResponseDtoRecordsInner',
            'updatedAt',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
