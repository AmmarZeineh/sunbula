// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_account_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminAccountDto extends AdminAccountDto {
  @override
  final String accountId;
  @override
  final String phone;
  @override
  final String? fullName;
  @override
  final bool hasPassword;
  @override
  final BuiltList<AdminAccountDtoRolesInner> roles;

  factory _$AdminAccountDto([void Function(AdminAccountDtoBuilder)? updates]) =>
      (AdminAccountDtoBuilder()..update(updates))._build();

  _$AdminAccountDto._({
    required this.accountId,
    required this.phone,
    this.fullName,
    required this.hasPassword,
    required this.roles,
  }) : super._();
  @override
  AdminAccountDto rebuild(void Function(AdminAccountDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminAccountDtoBuilder toBuilder() => AdminAccountDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminAccountDto &&
        accountId == other.accountId &&
        phone == other.phone &&
        fullName == other.fullName &&
        hasPassword == other.hasPassword &&
        roles == other.roles;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accountId.hashCode);
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, fullName.hashCode);
    _$hash = $jc(_$hash, hasPassword.hashCode);
    _$hash = $jc(_$hash, roles.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminAccountDto')
          ..add('accountId', accountId)
          ..add('phone', phone)
          ..add('fullName', fullName)
          ..add('hasPassword', hasPassword)
          ..add('roles', roles))
        .toString();
  }
}

class AdminAccountDtoBuilder
    implements Builder<AdminAccountDto, AdminAccountDtoBuilder> {
  _$AdminAccountDto? _$v;

  String? _accountId;
  String? get accountId => _$this._accountId;
  set accountId(String? accountId) => _$this._accountId = accountId;

  String? _phone;
  String? get phone => _$this._phone;
  set phone(String? phone) => _$this._phone = phone;

  String? _fullName;
  String? get fullName => _$this._fullName;
  set fullName(String? fullName) => _$this._fullName = fullName;

  bool? _hasPassword;
  bool? get hasPassword => _$this._hasPassword;
  set hasPassword(bool? hasPassword) => _$this._hasPassword = hasPassword;

  ListBuilder<AdminAccountDtoRolesInner>? _roles;
  ListBuilder<AdminAccountDtoRolesInner> get roles =>
      _$this._roles ??= ListBuilder<AdminAccountDtoRolesInner>();
  set roles(ListBuilder<AdminAccountDtoRolesInner>? roles) =>
      _$this._roles = roles;

  AdminAccountDtoBuilder() {
    AdminAccountDto._defaults(this);
  }

  AdminAccountDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accountId = $v.accountId;
      _phone = $v.phone;
      _fullName = $v.fullName;
      _hasPassword = $v.hasPassword;
      _roles = $v.roles.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminAccountDto other) {
    _$v = other as _$AdminAccountDto;
  }

  @override
  void update(void Function(AdminAccountDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminAccountDto build() => _build();

  _$AdminAccountDto _build() {
    _$AdminAccountDto _$result;
    try {
      _$result =
          _$v ??
          _$AdminAccountDto._(
            accountId: BuiltValueNullFieldError.checkNotNull(
              accountId,
              r'AdminAccountDto',
              'accountId',
            ),
            phone: BuiltValueNullFieldError.checkNotNull(
              phone,
              r'AdminAccountDto',
              'phone',
            ),
            fullName: fullName,
            hasPassword: BuiltValueNullFieldError.checkNotNull(
              hasPassword,
              r'AdminAccountDto',
              'hasPassword',
            ),
            roles: roles.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'roles';
        roles.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'AdminAccountDto',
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
