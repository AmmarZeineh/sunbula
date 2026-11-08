// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_attendance_dto_records_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SyncAttendanceDtoRecordsInnerStatusEnum
_$syncAttendanceDtoRecordsInnerStatusEnum_PRESENT =
    const SyncAttendanceDtoRecordsInnerStatusEnum._('PRESENT');
const SyncAttendanceDtoRecordsInnerStatusEnum
_$syncAttendanceDtoRecordsInnerStatusEnum_ABSENT =
    const SyncAttendanceDtoRecordsInnerStatusEnum._('ABSENT');
const SyncAttendanceDtoRecordsInnerStatusEnum
_$syncAttendanceDtoRecordsInnerStatusEnum_LATE =
    const SyncAttendanceDtoRecordsInnerStatusEnum._('LATE');
const SyncAttendanceDtoRecordsInnerStatusEnum
_$syncAttendanceDtoRecordsInnerStatusEnum_EXCUSED =
    const SyncAttendanceDtoRecordsInnerStatusEnum._('EXCUSED');

SyncAttendanceDtoRecordsInnerStatusEnum
_$syncAttendanceDtoRecordsInnerStatusEnumValueOf(String name) {
  switch (name) {
    case 'PRESENT':
      return _$syncAttendanceDtoRecordsInnerStatusEnum_PRESENT;
    case 'ABSENT':
      return _$syncAttendanceDtoRecordsInnerStatusEnum_ABSENT;
    case 'LATE':
      return _$syncAttendanceDtoRecordsInnerStatusEnum_LATE;
    case 'EXCUSED':
      return _$syncAttendanceDtoRecordsInnerStatusEnum_EXCUSED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SyncAttendanceDtoRecordsInnerStatusEnum>
_$syncAttendanceDtoRecordsInnerStatusEnumValues =
    BuiltSet<SyncAttendanceDtoRecordsInnerStatusEnum>(
      const <SyncAttendanceDtoRecordsInnerStatusEnum>[
        _$syncAttendanceDtoRecordsInnerStatusEnum_PRESENT,
        _$syncAttendanceDtoRecordsInnerStatusEnum_ABSENT,
        _$syncAttendanceDtoRecordsInnerStatusEnum_LATE,
        _$syncAttendanceDtoRecordsInnerStatusEnum_EXCUSED,
      ],
    );

Serializer<SyncAttendanceDtoRecordsInnerStatusEnum>
_$syncAttendanceDtoRecordsInnerStatusEnumSerializer =
    _$SyncAttendanceDtoRecordsInnerStatusEnumSerializer();

class _$SyncAttendanceDtoRecordsInnerStatusEnumSerializer
    implements PrimitiveSerializer<SyncAttendanceDtoRecordsInnerStatusEnum> {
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
    SyncAttendanceDtoRecordsInnerStatusEnum,
  ];
  @override
  final String wireName = 'SyncAttendanceDtoRecordsInnerStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    SyncAttendanceDtoRecordsInnerStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  SyncAttendanceDtoRecordsInnerStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => SyncAttendanceDtoRecordsInnerStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$SyncAttendanceDtoRecordsInner extends SyncAttendanceDtoRecordsInner {
  @override
  final String clientRecordId;
  @override
  final String studentId;
  @override
  final SyncAttendanceDtoRecordsInnerStatusEnum status;
  @override
  final DateTime recordedAt;

  factory _$SyncAttendanceDtoRecordsInner([
    void Function(SyncAttendanceDtoRecordsInnerBuilder)? updates,
  ]) => (SyncAttendanceDtoRecordsInnerBuilder()..update(updates))._build();

  _$SyncAttendanceDtoRecordsInner._({
    required this.clientRecordId,
    required this.studentId,
    required this.status,
    required this.recordedAt,
  }) : super._();
  @override
  SyncAttendanceDtoRecordsInner rebuild(
    void Function(SyncAttendanceDtoRecordsInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  SyncAttendanceDtoRecordsInnerBuilder toBuilder() =>
      SyncAttendanceDtoRecordsInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SyncAttendanceDtoRecordsInner &&
        clientRecordId == other.clientRecordId &&
        studentId == other.studentId &&
        status == other.status &&
        recordedAt == other.recordedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clientRecordId.hashCode);
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, recordedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SyncAttendanceDtoRecordsInner')
          ..add('clientRecordId', clientRecordId)
          ..add('studentId', studentId)
          ..add('status', status)
          ..add('recordedAt', recordedAt))
        .toString();
  }
}

class SyncAttendanceDtoRecordsInnerBuilder
    implements
        Builder<
          SyncAttendanceDtoRecordsInner,
          SyncAttendanceDtoRecordsInnerBuilder
        > {
  _$SyncAttendanceDtoRecordsInner? _$v;

  String? _clientRecordId;
  String? get clientRecordId => _$this._clientRecordId;
  set clientRecordId(String? clientRecordId) =>
      _$this._clientRecordId = clientRecordId;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  SyncAttendanceDtoRecordsInnerStatusEnum? _status;
  SyncAttendanceDtoRecordsInnerStatusEnum? get status => _$this._status;
  set status(SyncAttendanceDtoRecordsInnerStatusEnum? status) =>
      _$this._status = status;

  DateTime? _recordedAt;
  DateTime? get recordedAt => _$this._recordedAt;
  set recordedAt(DateTime? recordedAt) => _$this._recordedAt = recordedAt;

  SyncAttendanceDtoRecordsInnerBuilder() {
    SyncAttendanceDtoRecordsInner._defaults(this);
  }

  SyncAttendanceDtoRecordsInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clientRecordId = $v.clientRecordId;
      _studentId = $v.studentId;
      _status = $v.status;
      _recordedAt = $v.recordedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SyncAttendanceDtoRecordsInner other) {
    _$v = other as _$SyncAttendanceDtoRecordsInner;
  }

  @override
  void update(void Function(SyncAttendanceDtoRecordsInnerBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SyncAttendanceDtoRecordsInner build() => _build();

  _$SyncAttendanceDtoRecordsInner _build() {
    final _$result =
        _$v ??
        _$SyncAttendanceDtoRecordsInner._(
          clientRecordId: BuiltValueNullFieldError.checkNotNull(
            clientRecordId,
            r'SyncAttendanceDtoRecordsInner',
            'clientRecordId',
          ),
          studentId: BuiltValueNullFieldError.checkNotNull(
            studentId,
            r'SyncAttendanceDtoRecordsInner',
            'studentId',
          ),
          status: BuiltValueNullFieldError.checkNotNull(
            status,
            r'SyncAttendanceDtoRecordsInner',
            'status',
          ),
          recordedAt: BuiltValueNullFieldError.checkNotNull(
            recordedAt,
            r'SyncAttendanceDtoRecordsInner',
            'recordedAt',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
