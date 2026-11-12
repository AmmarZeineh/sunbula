// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'circle_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CircleDtoStatusEnum _$circleDtoStatusEnum_ACTIVE =
    const CircleDtoStatusEnum._('ACTIVE');
const CircleDtoStatusEnum _$circleDtoStatusEnum_ARCHIVED =
    const CircleDtoStatusEnum._('ARCHIVED');

CircleDtoStatusEnum _$circleDtoStatusEnumValueOf(String name) {
  switch (name) {
    case 'ACTIVE':
      return _$circleDtoStatusEnum_ACTIVE;
    case 'ARCHIVED':
      return _$circleDtoStatusEnum_ARCHIVED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CircleDtoStatusEnum> _$circleDtoStatusEnumValues =
    BuiltSet<CircleDtoStatusEnum>(const <CircleDtoStatusEnum>[
      _$circleDtoStatusEnum_ACTIVE,
      _$circleDtoStatusEnum_ARCHIVED,
    ]);

Serializer<CircleDtoStatusEnum> _$circleDtoStatusEnumSerializer =
    _$CircleDtoStatusEnumSerializer();

class _$CircleDtoStatusEnumSerializer
    implements PrimitiveSerializer<CircleDtoStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ACTIVE': 'ACTIVE',
    'ARCHIVED': 'ARCHIVED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ACTIVE': 'ACTIVE',
    'ARCHIVED': 'ARCHIVED',
  };

  @override
  final Iterable<Type> types = const <Type>[CircleDtoStatusEnum];
  @override
  final String wireName = 'CircleDtoStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    CircleDtoStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  CircleDtoStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => CircleDtoStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$CircleDto extends CircleDto {
  @override
  final String id;
  @override
  final String mosqueId;
  @override
  final String name;
  @override
  final String teacherAccountId;
  @override
  final String teacherPhone;
  @override
  final String? teacherName;
  @override
  final BuiltList<num> scheduleDays;
  @override
  final CircleDtoStatusEnum status;
  @override
  final String createdAt;
  @override
  final String? archivedAt;

  factory _$CircleDto([void Function(CircleDtoBuilder)? updates]) =>
      (CircleDtoBuilder()..update(updates))._build();

  _$CircleDto._({
    required this.id,
    required this.mosqueId,
    required this.name,
    required this.teacherAccountId,
    required this.teacherPhone,
    this.teacherName,
    required this.scheduleDays,
    required this.status,
    required this.createdAt,
    this.archivedAt,
  }) : super._();
  @override
  CircleDto rebuild(void Function(CircleDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CircleDtoBuilder toBuilder() => CircleDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CircleDto &&
        id == other.id &&
        mosqueId == other.mosqueId &&
        name == other.name &&
        teacherAccountId == other.teacherAccountId &&
        teacherPhone == other.teacherPhone &&
        teacherName == other.teacherName &&
        scheduleDays == other.scheduleDays &&
        status == other.status &&
        createdAt == other.createdAt &&
        archivedAt == other.archivedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, mosqueId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, teacherAccountId.hashCode);
    _$hash = $jc(_$hash, teacherPhone.hashCode);
    _$hash = $jc(_$hash, teacherName.hashCode);
    _$hash = $jc(_$hash, scheduleDays.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, archivedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CircleDto')
          ..add('id', id)
          ..add('mosqueId', mosqueId)
          ..add('name', name)
          ..add('teacherAccountId', teacherAccountId)
          ..add('teacherPhone', teacherPhone)
          ..add('teacherName', teacherName)
          ..add('scheduleDays', scheduleDays)
          ..add('status', status)
          ..add('createdAt', createdAt)
          ..add('archivedAt', archivedAt))
        .toString();
  }
}

class CircleDtoBuilder implements Builder<CircleDto, CircleDtoBuilder> {
  _$CircleDto? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _mosqueId;
  String? get mosqueId => _$this._mosqueId;
  set mosqueId(String? mosqueId) => _$this._mosqueId = mosqueId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _teacherAccountId;
  String? get teacherAccountId => _$this._teacherAccountId;
  set teacherAccountId(String? teacherAccountId) =>
      _$this._teacherAccountId = teacherAccountId;

  String? _teacherPhone;
  String? get teacherPhone => _$this._teacherPhone;
  set teacherPhone(String? teacherPhone) => _$this._teacherPhone = teacherPhone;

  String? _teacherName;
  String? get teacherName => _$this._teacherName;
  set teacherName(String? teacherName) => _$this._teacherName = teacherName;

  ListBuilder<num>? _scheduleDays;
  ListBuilder<num> get scheduleDays =>
      _$this._scheduleDays ??= ListBuilder<num>();
  set scheduleDays(ListBuilder<num>? scheduleDays) =>
      _$this._scheduleDays = scheduleDays;

  CircleDtoStatusEnum? _status;
  CircleDtoStatusEnum? get status => _$this._status;
  set status(CircleDtoStatusEnum? status) => _$this._status = status;

  String? _createdAt;
  String? get createdAt => _$this._createdAt;
  set createdAt(String? createdAt) => _$this._createdAt = createdAt;

  String? _archivedAt;
  String? get archivedAt => _$this._archivedAt;
  set archivedAt(String? archivedAt) => _$this._archivedAt = archivedAt;

  CircleDtoBuilder() {
    CircleDto._defaults(this);
  }

  CircleDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _mosqueId = $v.mosqueId;
      _name = $v.name;
      _teacherAccountId = $v.teacherAccountId;
      _teacherPhone = $v.teacherPhone;
      _teacherName = $v.teacherName;
      _scheduleDays = $v.scheduleDays.toBuilder();
      _status = $v.status;
      _createdAt = $v.createdAt;
      _archivedAt = $v.archivedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CircleDto other) {
    _$v = other as _$CircleDto;
  }

  @override
  void update(void Function(CircleDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CircleDto build() => _build();

  _$CircleDto _build() {
    _$CircleDto _$result;
    try {
      _$result =
          _$v ??
          _$CircleDto._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'CircleDto', 'id'),
            mosqueId: BuiltValueNullFieldError.checkNotNull(
              mosqueId,
              r'CircleDto',
              'mosqueId',
            ),
            name: BuiltValueNullFieldError.checkNotNull(
              name,
              r'CircleDto',
              'name',
            ),
            teacherAccountId: BuiltValueNullFieldError.checkNotNull(
              teacherAccountId,
              r'CircleDto',
              'teacherAccountId',
            ),
            teacherPhone: BuiltValueNullFieldError.checkNotNull(
              teacherPhone,
              r'CircleDto',
              'teacherPhone',
            ),
            teacherName: teacherName,
            scheduleDays: scheduleDays.build(),
            status: BuiltValueNullFieldError.checkNotNull(
              status,
              r'CircleDto',
              'status',
            ),
            createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt,
              r'CircleDto',
              'createdAt',
            ),
            archivedAt: archivedAt,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'scheduleDays';
        scheduleDays.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'CircleDto',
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
