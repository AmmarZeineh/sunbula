// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_account_dto_roles_inner_one_of1.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AdminAccountDtoRolesInnerOneOf1RoleEnum
_$adminAccountDtoRolesInnerOneOf1RoleEnum_MANAGER =
    const AdminAccountDtoRolesInnerOneOf1RoleEnum._('MANAGER');

AdminAccountDtoRolesInnerOneOf1RoleEnum
_$adminAccountDtoRolesInnerOneOf1RoleEnumValueOf(String name) {
  switch (name) {
    case 'MANAGER':
      return _$adminAccountDtoRolesInnerOneOf1RoleEnum_MANAGER;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AdminAccountDtoRolesInnerOneOf1RoleEnum>
_$adminAccountDtoRolesInnerOneOf1RoleEnumValues =
    BuiltSet<AdminAccountDtoRolesInnerOneOf1RoleEnum>(
      const <AdminAccountDtoRolesInnerOneOf1RoleEnum>[
        _$adminAccountDtoRolesInnerOneOf1RoleEnum_MANAGER,
      ],
    );

Serializer<AdminAccountDtoRolesInnerOneOf1RoleEnum>
_$adminAccountDtoRolesInnerOneOf1RoleEnumSerializer =
    _$AdminAccountDtoRolesInnerOneOf1RoleEnumSerializer();

class _$AdminAccountDtoRolesInnerOneOf1RoleEnumSerializer
    implements PrimitiveSerializer<AdminAccountDtoRolesInnerOneOf1RoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'MANAGER': 'MANAGER',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'MANAGER': 'MANAGER',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AdminAccountDtoRolesInnerOneOf1RoleEnum,
  ];
  @override
  final String wireName = 'AdminAccountDtoRolesInnerOneOf1RoleEnum';

  @override
  Object serialize(
    Serializers serializers,
    AdminAccountDtoRolesInnerOneOf1RoleEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  AdminAccountDtoRolesInnerOneOf1RoleEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => AdminAccountDtoRolesInnerOneOf1RoleEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$AdminAccountDtoRolesInnerOneOf1
    extends AdminAccountDtoRolesInnerOneOf1 {
  @override
  final AdminAccountDtoRolesInnerOneOf1RoleEnum role;
  @override
  final String mosqueId;
  @override
  final String mosqueName;
  @override
  final int activeCircleCount;
  @override
  final int activeStudentCount;

  factory _$AdminAccountDtoRolesInnerOneOf1([
    void Function(AdminAccountDtoRolesInnerOneOf1Builder)? updates,
  ]) => (AdminAccountDtoRolesInnerOneOf1Builder()..update(updates))._build();

  _$AdminAccountDtoRolesInnerOneOf1._({
    required this.role,
    required this.mosqueId,
    required this.mosqueName,
    required this.activeCircleCount,
    required this.activeStudentCount,
  }) : super._();
  @override
  AdminAccountDtoRolesInnerOneOf1 rebuild(
    void Function(AdminAccountDtoRolesInnerOneOf1Builder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  AdminAccountDtoRolesInnerOneOf1Builder toBuilder() =>
      AdminAccountDtoRolesInnerOneOf1Builder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminAccountDtoRolesInnerOneOf1 &&
        role == other.role &&
        mosqueId == other.mosqueId &&
        mosqueName == other.mosqueName &&
        activeCircleCount == other.activeCircleCount &&
        activeStudentCount == other.activeStudentCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, mosqueId.hashCode);
    _$hash = $jc(_$hash, mosqueName.hashCode);
    _$hash = $jc(_$hash, activeCircleCount.hashCode);
    _$hash = $jc(_$hash, activeStudentCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminAccountDtoRolesInnerOneOf1')
          ..add('role', role)
          ..add('mosqueId', mosqueId)
          ..add('mosqueName', mosqueName)
          ..add('activeCircleCount', activeCircleCount)
          ..add('activeStudentCount', activeStudentCount))
        .toString();
  }
}

class AdminAccountDtoRolesInnerOneOf1Builder
    implements
        Builder<
          AdminAccountDtoRolesInnerOneOf1,
          AdminAccountDtoRolesInnerOneOf1Builder
        > {
  _$AdminAccountDtoRolesInnerOneOf1? _$v;

  AdminAccountDtoRolesInnerOneOf1RoleEnum? _role;
  AdminAccountDtoRolesInnerOneOf1RoleEnum? get role => _$this._role;
  set role(AdminAccountDtoRolesInnerOneOf1RoleEnum? role) =>
      _$this._role = role;

  String? _mosqueId;
  String? get mosqueId => _$this._mosqueId;
  set mosqueId(String? mosqueId) => _$this._mosqueId = mosqueId;

  String? _mosqueName;
  String? get mosqueName => _$this._mosqueName;
  set mosqueName(String? mosqueName) => _$this._mosqueName = mosqueName;

  int? _activeCircleCount;
  int? get activeCircleCount => _$this._activeCircleCount;
  set activeCircleCount(int? activeCircleCount) =>
      _$this._activeCircleCount = activeCircleCount;

  int? _activeStudentCount;
  int? get activeStudentCount => _$this._activeStudentCount;
  set activeStudentCount(int? activeStudentCount) =>
      _$this._activeStudentCount = activeStudentCount;

  AdminAccountDtoRolesInnerOneOf1Builder() {
    AdminAccountDtoRolesInnerOneOf1._defaults(this);
  }

  AdminAccountDtoRolesInnerOneOf1Builder get _$this {
    final $v = _$v;
    if ($v != null) {
      _role = $v.role;
      _mosqueId = $v.mosqueId;
      _mosqueName = $v.mosqueName;
      _activeCircleCount = $v.activeCircleCount;
      _activeStudentCount = $v.activeStudentCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminAccountDtoRolesInnerOneOf1 other) {
    _$v = other as _$AdminAccountDtoRolesInnerOneOf1;
  }

  @override
  void update(void Function(AdminAccountDtoRolesInnerOneOf1Builder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminAccountDtoRolesInnerOneOf1 build() => _build();

  _$AdminAccountDtoRolesInnerOneOf1 _build() {
    final _$result =
        _$v ??
        _$AdminAccountDtoRolesInnerOneOf1._(
          role: BuiltValueNullFieldError.checkNotNull(
            role,
            r'AdminAccountDtoRolesInnerOneOf1',
            'role',
          ),
          mosqueId: BuiltValueNullFieldError.checkNotNull(
            mosqueId,
            r'AdminAccountDtoRolesInnerOneOf1',
            'mosqueId',
          ),
          mosqueName: BuiltValueNullFieldError.checkNotNull(
            mosqueName,
            r'AdminAccountDtoRolesInnerOneOf1',
            'mosqueName',
          ),
          activeCircleCount: BuiltValueNullFieldError.checkNotNull(
            activeCircleCount,
            r'AdminAccountDtoRolesInnerOneOf1',
            'activeCircleCount',
          ),
          activeStudentCount: BuiltValueNullFieldError.checkNotNull(
            activeStudentCount,
            r'AdminAccountDtoRolesInnerOneOf1',
            'activeStudentCount',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
