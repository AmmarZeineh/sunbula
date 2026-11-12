// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mosque_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MosqueDtoStatusEnum _$mosqueDtoStatusEnum_ACTIVE =
    const MosqueDtoStatusEnum._('ACTIVE');
const MosqueDtoStatusEnum _$mosqueDtoStatusEnum_DEACTIVATED =
    const MosqueDtoStatusEnum._('DEACTIVATED');

MosqueDtoStatusEnum _$mosqueDtoStatusEnumValueOf(String name) {
  switch (name) {
    case 'ACTIVE':
      return _$mosqueDtoStatusEnum_ACTIVE;
    case 'DEACTIVATED':
      return _$mosqueDtoStatusEnum_DEACTIVATED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MosqueDtoStatusEnum> _$mosqueDtoStatusEnumValues =
    BuiltSet<MosqueDtoStatusEnum>(const <MosqueDtoStatusEnum>[
      _$mosqueDtoStatusEnum_ACTIVE,
      _$mosqueDtoStatusEnum_DEACTIVATED,
    ]);

Serializer<MosqueDtoStatusEnum> _$mosqueDtoStatusEnumSerializer =
    _$MosqueDtoStatusEnumSerializer();

class _$MosqueDtoStatusEnumSerializer
    implements PrimitiveSerializer<MosqueDtoStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ACTIVE': 'ACTIVE',
    'DEACTIVATED': 'DEACTIVATED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ACTIVE': 'ACTIVE',
    'DEACTIVATED': 'DEACTIVATED',
  };

  @override
  final Iterable<Type> types = const <Type>[MosqueDtoStatusEnum];
  @override
  final String wireName = 'MosqueDtoStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    MosqueDtoStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  MosqueDtoStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => MosqueDtoStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$MosqueDto extends MosqueDto {
  @override
  final String id;
  @override
  final String name;
  @override
  final MosqueDtoStatusEnum status;
  @override
  final String managerAccountId;
  @override
  final String managerPhone;
  @override
  final String? managerName;
  @override
  final bool managerJoined;
  @override
  final String createdAt;
  @override
  final String? deactivatedAt;

  factory _$MosqueDto([void Function(MosqueDtoBuilder)? updates]) =>
      (MosqueDtoBuilder()..update(updates))._build();

  _$MosqueDto._({
    required this.id,
    required this.name,
    required this.status,
    required this.managerAccountId,
    required this.managerPhone,
    this.managerName,
    required this.managerJoined,
    required this.createdAt,
    this.deactivatedAt,
  }) : super._();
  @override
  MosqueDto rebuild(void Function(MosqueDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MosqueDtoBuilder toBuilder() => MosqueDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MosqueDto &&
        id == other.id &&
        name == other.name &&
        status == other.status &&
        managerAccountId == other.managerAccountId &&
        managerPhone == other.managerPhone &&
        managerName == other.managerName &&
        managerJoined == other.managerJoined &&
        createdAt == other.createdAt &&
        deactivatedAt == other.deactivatedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, managerAccountId.hashCode);
    _$hash = $jc(_$hash, managerPhone.hashCode);
    _$hash = $jc(_$hash, managerName.hashCode);
    _$hash = $jc(_$hash, managerJoined.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, deactivatedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MosqueDto')
          ..add('id', id)
          ..add('name', name)
          ..add('status', status)
          ..add('managerAccountId', managerAccountId)
          ..add('managerPhone', managerPhone)
          ..add('managerName', managerName)
          ..add('managerJoined', managerJoined)
          ..add('createdAt', createdAt)
          ..add('deactivatedAt', deactivatedAt))
        .toString();
  }
}

class MosqueDtoBuilder implements Builder<MosqueDto, MosqueDtoBuilder> {
  _$MosqueDto? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  MosqueDtoStatusEnum? _status;
  MosqueDtoStatusEnum? get status => _$this._status;
  set status(MosqueDtoStatusEnum? status) => _$this._status = status;

  String? _managerAccountId;
  String? get managerAccountId => _$this._managerAccountId;
  set managerAccountId(String? managerAccountId) =>
      _$this._managerAccountId = managerAccountId;

  String? _managerPhone;
  String? get managerPhone => _$this._managerPhone;
  set managerPhone(String? managerPhone) => _$this._managerPhone = managerPhone;

  String? _managerName;
  String? get managerName => _$this._managerName;
  set managerName(String? managerName) => _$this._managerName = managerName;

  bool? _managerJoined;
  bool? get managerJoined => _$this._managerJoined;
  set managerJoined(bool? managerJoined) =>
      _$this._managerJoined = managerJoined;

  String? _createdAt;
  String? get createdAt => _$this._createdAt;
  set createdAt(String? createdAt) => _$this._createdAt = createdAt;

  String? _deactivatedAt;
  String? get deactivatedAt => _$this._deactivatedAt;
  set deactivatedAt(String? deactivatedAt) =>
      _$this._deactivatedAt = deactivatedAt;

  MosqueDtoBuilder() {
    MosqueDto._defaults(this);
  }

  MosqueDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _status = $v.status;
      _managerAccountId = $v.managerAccountId;
      _managerPhone = $v.managerPhone;
      _managerName = $v.managerName;
      _managerJoined = $v.managerJoined;
      _createdAt = $v.createdAt;
      _deactivatedAt = $v.deactivatedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MosqueDto other) {
    _$v = other as _$MosqueDto;
  }

  @override
  void update(void Function(MosqueDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MosqueDto build() => _build();

  _$MosqueDto _build() {
    final _$result =
        _$v ??
        _$MosqueDto._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'MosqueDto', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'MosqueDto',
            'name',
          ),
          status: BuiltValueNullFieldError.checkNotNull(
            status,
            r'MosqueDto',
            'status',
          ),
          managerAccountId: BuiltValueNullFieldError.checkNotNull(
            managerAccountId,
            r'MosqueDto',
            'managerAccountId',
          ),
          managerPhone: BuiltValueNullFieldError.checkNotNull(
            managerPhone,
            r'MosqueDto',
            'managerPhone',
          ),
          managerName: managerName,
          managerJoined: BuiltValueNullFieldError.checkNotNull(
            managerJoined,
            r'MosqueDto',
            'managerJoined',
          ),
          createdAt: BuiltValueNullFieldError.checkNotNull(
            createdAt,
            r'MosqueDto',
            'createdAt',
          ),
          deactivatedAt: deactivatedAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
