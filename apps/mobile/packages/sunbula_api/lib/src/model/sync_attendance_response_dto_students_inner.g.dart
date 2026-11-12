// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_attendance_response_dto_students_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SyncAttendanceResponseDtoStudentsInnerStatusEnum
_$syncAttendanceResponseDtoStudentsInnerStatusEnum_PRESENT =
    const SyncAttendanceResponseDtoStudentsInnerStatusEnum._('PRESENT');
const SyncAttendanceResponseDtoStudentsInnerStatusEnum
_$syncAttendanceResponseDtoStudentsInnerStatusEnum_ABSENT =
    const SyncAttendanceResponseDtoStudentsInnerStatusEnum._('ABSENT');
const SyncAttendanceResponseDtoStudentsInnerStatusEnum
_$syncAttendanceResponseDtoStudentsInnerStatusEnum_LATE =
    const SyncAttendanceResponseDtoStudentsInnerStatusEnum._('LATE');
const SyncAttendanceResponseDtoStudentsInnerStatusEnum
_$syncAttendanceResponseDtoStudentsInnerStatusEnum_EXCUSED =
    const SyncAttendanceResponseDtoStudentsInnerStatusEnum._('EXCUSED');

SyncAttendanceResponseDtoStudentsInnerStatusEnum
_$syncAttendanceResponseDtoStudentsInnerStatusEnumValueOf(String name) {
  switch (name) {
    case 'PRESENT':
      return _$syncAttendanceResponseDtoStudentsInnerStatusEnum_PRESENT;
    case 'ABSENT':
      return _$syncAttendanceResponseDtoStudentsInnerStatusEnum_ABSENT;
    case 'LATE':
      return _$syncAttendanceResponseDtoStudentsInnerStatusEnum_LATE;
    case 'EXCUSED':
      return _$syncAttendanceResponseDtoStudentsInnerStatusEnum_EXCUSED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SyncAttendanceResponseDtoStudentsInnerStatusEnum>
_$syncAttendanceResponseDtoStudentsInnerStatusEnumValues =
    BuiltSet<SyncAttendanceResponseDtoStudentsInnerStatusEnum>(
      const <SyncAttendanceResponseDtoStudentsInnerStatusEnum>[
        _$syncAttendanceResponseDtoStudentsInnerStatusEnum_PRESENT,
        _$syncAttendanceResponseDtoStudentsInnerStatusEnum_ABSENT,
        _$syncAttendanceResponseDtoStudentsInnerStatusEnum_LATE,
        _$syncAttendanceResponseDtoStudentsInnerStatusEnum_EXCUSED,
      ],
    );

Serializer<SyncAttendanceResponseDtoStudentsInnerStatusEnum>
_$syncAttendanceResponseDtoStudentsInnerStatusEnumSerializer =
    _$SyncAttendanceResponseDtoStudentsInnerStatusEnumSerializer();

class _$SyncAttendanceResponseDtoStudentsInnerStatusEnumSerializer
    implements
        PrimitiveSerializer<SyncAttendanceResponseDtoStudentsInnerStatusEnum> {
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
    SyncAttendanceResponseDtoStudentsInnerStatusEnum,
  ];
  @override
  final String wireName = 'SyncAttendanceResponseDtoStudentsInnerStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    SyncAttendanceResponseDtoStudentsInnerStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  SyncAttendanceResponseDtoStudentsInnerStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => SyncAttendanceResponseDtoStudentsInnerStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$SyncAttendanceResponseDtoStudentsInner
    extends SyncAttendanceResponseDtoStudentsInner {
  @override
  final String id;
  @override
  final String fullName;
  @override
  final SyncAttendanceResponseDtoStudentsInnerStatusEnum? status;

  factory _$SyncAttendanceResponseDtoStudentsInner([
    void Function(SyncAttendanceResponseDtoStudentsInnerBuilder)? updates,
  ]) => (SyncAttendanceResponseDtoStudentsInnerBuilder()..update(updates))
      ._build();

  _$SyncAttendanceResponseDtoStudentsInner._({
    required this.id,
    required this.fullName,
    this.status,
  }) : super._();
  @override
  SyncAttendanceResponseDtoStudentsInner rebuild(
    void Function(SyncAttendanceResponseDtoStudentsInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  SyncAttendanceResponseDtoStudentsInnerBuilder toBuilder() =>
      SyncAttendanceResponseDtoStudentsInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SyncAttendanceResponseDtoStudentsInner &&
        id == other.id &&
        fullName == other.fullName &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, fullName.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
            r'SyncAttendanceResponseDtoStudentsInner',
          )
          ..add('id', id)
          ..add('fullName', fullName)
          ..add('status', status))
        .toString();
  }
}

class SyncAttendanceResponseDtoStudentsInnerBuilder
    implements
        Builder<
          SyncAttendanceResponseDtoStudentsInner,
          SyncAttendanceResponseDtoStudentsInnerBuilder
        > {
  _$SyncAttendanceResponseDtoStudentsInner? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _fullName;
  String? get fullName => _$this._fullName;
  set fullName(String? fullName) => _$this._fullName = fullName;

  SyncAttendanceResponseDtoStudentsInnerStatusEnum? _status;
  SyncAttendanceResponseDtoStudentsInnerStatusEnum? get status =>
      _$this._status;
  set status(SyncAttendanceResponseDtoStudentsInnerStatusEnum? status) =>
      _$this._status = status;

  SyncAttendanceResponseDtoStudentsInnerBuilder() {
    SyncAttendanceResponseDtoStudentsInner._defaults(this);
  }

  SyncAttendanceResponseDtoStudentsInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _fullName = $v.fullName;
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SyncAttendanceResponseDtoStudentsInner other) {
    _$v = other as _$SyncAttendanceResponseDtoStudentsInner;
  }

  @override
  void update(
    void Function(SyncAttendanceResponseDtoStudentsInnerBuilder)? updates,
  ) {
    if (updates != null) updates(this);
  }

  @override
  SyncAttendanceResponseDtoStudentsInner build() => _build();

  _$SyncAttendanceResponseDtoStudentsInner _build() {
    final _$result =
        _$v ??
        _$SyncAttendanceResponseDtoStudentsInner._(
          id: BuiltValueNullFieldError.checkNotNull(
            id,
            r'SyncAttendanceResponseDtoStudentsInner',
            'id',
          ),
          fullName: BuiltValueNullFieldError.checkNotNull(
            fullName,
            r'SyncAttendanceResponseDtoStudentsInner',
            'fullName',
          ),
          status: status,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
