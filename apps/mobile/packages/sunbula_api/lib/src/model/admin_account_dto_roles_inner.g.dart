// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_account_dto_roles_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AdminAccountDtoRolesInnerRoleEnum
_$adminAccountDtoRolesInnerRoleEnum_GUARDIAN =
    const AdminAccountDtoRolesInnerRoleEnum._('GUARDIAN');

AdminAccountDtoRolesInnerRoleEnum _$adminAccountDtoRolesInnerRoleEnumValueOf(
  String name,
) {
  switch (name) {
    case 'GUARDIAN':
      return _$adminAccountDtoRolesInnerRoleEnum_GUARDIAN;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AdminAccountDtoRolesInnerRoleEnum>
_$adminAccountDtoRolesInnerRoleEnumValues =
    BuiltSet<AdminAccountDtoRolesInnerRoleEnum>(
      const <AdminAccountDtoRolesInnerRoleEnum>[
        _$adminAccountDtoRolesInnerRoleEnum_GUARDIAN,
      ],
    );

Serializer<AdminAccountDtoRolesInnerRoleEnum>
_$adminAccountDtoRolesInnerRoleEnumSerializer =
    _$AdminAccountDtoRolesInnerRoleEnumSerializer();

class _$AdminAccountDtoRolesInnerRoleEnumSerializer
    implements PrimitiveSerializer<AdminAccountDtoRolesInnerRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'GUARDIAN': 'GUARDIAN',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'GUARDIAN': 'GUARDIAN',
  };

  @override
  final Iterable<Type> types = const <Type>[AdminAccountDtoRolesInnerRoleEnum];
  @override
  final String wireName = 'AdminAccountDtoRolesInnerRoleEnum';

  @override
  Object serialize(
    Serializers serializers,
    AdminAccountDtoRolesInnerRoleEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  AdminAccountDtoRolesInnerRoleEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => AdminAccountDtoRolesInnerRoleEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$AdminAccountDtoRolesInner extends AdminAccountDtoRolesInner {
  @override
  final OneOf oneOf;

  factory _$AdminAccountDtoRolesInner([
    void Function(AdminAccountDtoRolesInnerBuilder)? updates,
  ]) => (AdminAccountDtoRolesInnerBuilder()..update(updates))._build();

  _$AdminAccountDtoRolesInner._({required this.oneOf}) : super._();
  @override
  AdminAccountDtoRolesInner rebuild(
    void Function(AdminAccountDtoRolesInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  AdminAccountDtoRolesInnerBuilder toBuilder() =>
      AdminAccountDtoRolesInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminAccountDtoRolesInner && oneOf == other.oneOf;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, oneOf.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'AdminAccountDtoRolesInner',
    )..add('oneOf', oneOf)).toString();
  }
}

class AdminAccountDtoRolesInnerBuilder
    implements
        Builder<AdminAccountDtoRolesInner, AdminAccountDtoRolesInnerBuilder> {
  _$AdminAccountDtoRolesInner? _$v;

  OneOf? _oneOf;
  OneOf? get oneOf => _$this._oneOf;
  set oneOf(OneOf? oneOf) => _$this._oneOf = oneOf;

  AdminAccountDtoRolesInnerBuilder() {
    AdminAccountDtoRolesInner._defaults(this);
  }

  AdminAccountDtoRolesInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _oneOf = $v.oneOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminAccountDtoRolesInner other) {
    _$v = other as _$AdminAccountDtoRolesInner;
  }

  @override
  void update(void Function(AdminAccountDtoRolesInnerBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminAccountDtoRolesInner build() => _build();

  _$AdminAccountDtoRolesInner _build() {
    final _$result =
        _$v ??
        _$AdminAccountDtoRolesInner._(
          oneOf: BuiltValueNullFieldError.checkNotNull(
            oneOf,
            r'AdminAccountDtoRolesInner',
            'oneOf',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
