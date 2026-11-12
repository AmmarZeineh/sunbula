// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_account_dto_roles_inner_one_of.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AdminAccountDtoRolesInnerOneOfRoleEnum
_$adminAccountDtoRolesInnerOneOfRoleEnum_ADMIN =
    const AdminAccountDtoRolesInnerOneOfRoleEnum._('ADMIN');

AdminAccountDtoRolesInnerOneOfRoleEnum
_$adminAccountDtoRolesInnerOneOfRoleEnumValueOf(String name) {
  switch (name) {
    case 'ADMIN':
      return _$adminAccountDtoRolesInnerOneOfRoleEnum_ADMIN;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AdminAccountDtoRolesInnerOneOfRoleEnum>
_$adminAccountDtoRolesInnerOneOfRoleEnumValues =
    BuiltSet<AdminAccountDtoRolesInnerOneOfRoleEnum>(
      const <AdminAccountDtoRolesInnerOneOfRoleEnum>[
        _$adminAccountDtoRolesInnerOneOfRoleEnum_ADMIN,
      ],
    );

Serializer<AdminAccountDtoRolesInnerOneOfRoleEnum>
_$adminAccountDtoRolesInnerOneOfRoleEnumSerializer =
    _$AdminAccountDtoRolesInnerOneOfRoleEnumSerializer();

class _$AdminAccountDtoRolesInnerOneOfRoleEnumSerializer
    implements PrimitiveSerializer<AdminAccountDtoRolesInnerOneOfRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ADMIN': 'ADMIN',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ADMIN': 'ADMIN',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AdminAccountDtoRolesInnerOneOfRoleEnum,
  ];
  @override
  final String wireName = 'AdminAccountDtoRolesInnerOneOfRoleEnum';

  @override
  Object serialize(
    Serializers serializers,
    AdminAccountDtoRolesInnerOneOfRoleEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  AdminAccountDtoRolesInnerOneOfRoleEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => AdminAccountDtoRolesInnerOneOfRoleEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$AdminAccountDtoRolesInnerOneOf extends AdminAccountDtoRolesInnerOneOf {
  @override
  final AdminAccountDtoRolesInnerOneOfRoleEnum role;

  factory _$AdminAccountDtoRolesInnerOneOf([
    void Function(AdminAccountDtoRolesInnerOneOfBuilder)? updates,
  ]) => (AdminAccountDtoRolesInnerOneOfBuilder()..update(updates))._build();

  _$AdminAccountDtoRolesInnerOneOf._({required this.role}) : super._();
  @override
  AdminAccountDtoRolesInnerOneOf rebuild(
    void Function(AdminAccountDtoRolesInnerOneOfBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  AdminAccountDtoRolesInnerOneOfBuilder toBuilder() =>
      AdminAccountDtoRolesInnerOneOfBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminAccountDtoRolesInnerOneOf && role == other.role;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'AdminAccountDtoRolesInnerOneOf',
    )..add('role', role)).toString();
  }
}

class AdminAccountDtoRolesInnerOneOfBuilder
    implements
        Builder<
          AdminAccountDtoRolesInnerOneOf,
          AdminAccountDtoRolesInnerOneOfBuilder
        > {
  _$AdminAccountDtoRolesInnerOneOf? _$v;

  AdminAccountDtoRolesInnerOneOfRoleEnum? _role;
  AdminAccountDtoRolesInnerOneOfRoleEnum? get role => _$this._role;
  set role(AdminAccountDtoRolesInnerOneOfRoleEnum? role) => _$this._role = role;

  AdminAccountDtoRolesInnerOneOfBuilder() {
    AdminAccountDtoRolesInnerOneOf._defaults(this);
  }

  AdminAccountDtoRolesInnerOneOfBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _role = $v.role;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminAccountDtoRolesInnerOneOf other) {
    _$v = other as _$AdminAccountDtoRolesInnerOneOf;
  }

  @override
  void update(void Function(AdminAccountDtoRolesInnerOneOfBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminAccountDtoRolesInnerOneOf build() => _build();

  _$AdminAccountDtoRolesInnerOneOf _build() {
    final _$result =
        _$v ??
        _$AdminAccountDtoRolesInnerOneOf._(
          role: BuiltValueNullFieldError.checkNotNull(
            role,
            r'AdminAccountDtoRolesInnerOneOf',
            'role',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
