// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_response_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MeResponseDto extends MeResponseDto {
  @override
  final String accountId;
  @override
  final String phone;
  @override
  final String? fullName;
  @override
  final BuiltList<AdminAccountDtoRolesInner> roles;

  factory _$MeResponseDto([void Function(MeResponseDtoBuilder)? updates]) =>
      (MeResponseDtoBuilder()..update(updates))._build();

  _$MeResponseDto._({
    required this.accountId,
    required this.phone,
    this.fullName,
    required this.roles,
  }) : super._();
  @override
  MeResponseDto rebuild(void Function(MeResponseDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MeResponseDtoBuilder toBuilder() => MeResponseDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MeResponseDto &&
        accountId == other.accountId &&
        phone == other.phone &&
        fullName == other.fullName &&
        roles == other.roles;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accountId.hashCode);
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, fullName.hashCode);
    _$hash = $jc(_$hash, roles.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MeResponseDto')
          ..add('accountId', accountId)
          ..add('phone', phone)
          ..add('fullName', fullName)
          ..add('roles', roles))
        .toString();
  }
}

class MeResponseDtoBuilder
    implements Builder<MeResponseDto, MeResponseDtoBuilder> {
  _$MeResponseDto? _$v;

  String? _accountId;
  String? get accountId => _$this._accountId;
  set accountId(String? accountId) => _$this._accountId = accountId;

  String? _phone;
  String? get phone => _$this._phone;
  set phone(String? phone) => _$this._phone = phone;

  String? _fullName;
  String? get fullName => _$this._fullName;
  set fullName(String? fullName) => _$this._fullName = fullName;

  ListBuilder<AdminAccountDtoRolesInner>? _roles;
  ListBuilder<AdminAccountDtoRolesInner> get roles =>
      _$this._roles ??= ListBuilder<AdminAccountDtoRolesInner>();
  set roles(ListBuilder<AdminAccountDtoRolesInner>? roles) =>
      _$this._roles = roles;

  MeResponseDtoBuilder() {
    MeResponseDto._defaults(this);
  }

  MeResponseDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accountId = $v.accountId;
      _phone = $v.phone;
      _fullName = $v.fullName;
      _roles = $v.roles.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MeResponseDto other) {
    _$v = other as _$MeResponseDto;
  }

  @override
  void update(void Function(MeResponseDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MeResponseDto build() => _build();

  _$MeResponseDto _build() {
    _$MeResponseDto _$result;
    try {
      _$result =
          _$v ??
          _$MeResponseDto._(
            accountId: BuiltValueNullFieldError.checkNotNull(
              accountId,
              r'MeResponseDto',
              'accountId',
            ),
            phone: BuiltValueNullFieldError.checkNotNull(
              phone,
              r'MeResponseDto',
              'phone',
            ),
            fullName: fullName,
            roles: roles.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'roles';
        roles.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'MeResponseDto',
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
