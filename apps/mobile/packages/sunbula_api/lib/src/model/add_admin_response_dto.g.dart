// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_admin_response_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AddAdminResponseDto extends AddAdminResponseDto {
  @override
  final AdminDto admin;
  @override
  final IssuedInviteDto? invite;

  factory _$AddAdminResponseDto([
    void Function(AddAdminResponseDtoBuilder)? updates,
  ]) => (AddAdminResponseDtoBuilder()..update(updates))._build();

  _$AddAdminResponseDto._({required this.admin, this.invite}) : super._();
  @override
  AddAdminResponseDto rebuild(
    void Function(AddAdminResponseDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  AddAdminResponseDtoBuilder toBuilder() =>
      AddAdminResponseDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AddAdminResponseDto &&
        admin == other.admin &&
        invite == other.invite;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, admin.hashCode);
    _$hash = $jc(_$hash, invite.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AddAdminResponseDto')
          ..add('admin', admin)
          ..add('invite', invite))
        .toString();
  }
}

class AddAdminResponseDtoBuilder
    implements Builder<AddAdminResponseDto, AddAdminResponseDtoBuilder> {
  _$AddAdminResponseDto? _$v;

  AdminDtoBuilder? _admin;
  AdminDtoBuilder get admin => _$this._admin ??= AdminDtoBuilder();
  set admin(AdminDtoBuilder? admin) => _$this._admin = admin;

  IssuedInviteDtoBuilder? _invite;
  IssuedInviteDtoBuilder get invite =>
      _$this._invite ??= IssuedInviteDtoBuilder();
  set invite(IssuedInviteDtoBuilder? invite) => _$this._invite = invite;

  AddAdminResponseDtoBuilder() {
    AddAdminResponseDto._defaults(this);
  }

  AddAdminResponseDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _admin = $v.admin.toBuilder();
      _invite = $v.invite?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AddAdminResponseDto other) {
    _$v = other as _$AddAdminResponseDto;
  }

  @override
  void update(void Function(AddAdminResponseDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AddAdminResponseDto build() => _build();

  _$AddAdminResponseDto _build() {
    _$AddAdminResponseDto _$result;
    try {
      _$result =
          _$v ??
          _$AddAdminResponseDto._(
            admin: admin.build(),
            invite: _invite?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'admin';
        admin.build();
        _$failedField = 'invite';
        _invite?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'AddAdminResponseDto',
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
