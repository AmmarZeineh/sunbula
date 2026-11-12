// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'redeem_invite_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RedeemInviteDto extends RedeemInviteDto {
  @override
  final String phone;
  @override
  final String code;
  @override
  final String password;

  factory _$RedeemInviteDto([void Function(RedeemInviteDtoBuilder)? updates]) =>
      (RedeemInviteDtoBuilder()..update(updates))._build();

  _$RedeemInviteDto._({
    required this.phone,
    required this.code,
    required this.password,
  }) : super._();
  @override
  RedeemInviteDto rebuild(void Function(RedeemInviteDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RedeemInviteDtoBuilder toBuilder() => RedeemInviteDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RedeemInviteDto &&
        phone == other.phone &&
        code == other.code &&
        password == other.password;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, password.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RedeemInviteDto')
          ..add('phone', phone)
          ..add('code', code)
          ..add('password', password))
        .toString();
  }
}

class RedeemInviteDtoBuilder
    implements Builder<RedeemInviteDto, RedeemInviteDtoBuilder> {
  _$RedeemInviteDto? _$v;

  String? _phone;
  String? get phone => _$this._phone;
  set phone(String? phone) => _$this._phone = phone;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _password;
  String? get password => _$this._password;
  set password(String? password) => _$this._password = password;

  RedeemInviteDtoBuilder() {
    RedeemInviteDto._defaults(this);
  }

  RedeemInviteDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _phone = $v.phone;
      _code = $v.code;
      _password = $v.password;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RedeemInviteDto other) {
    _$v = other as _$RedeemInviteDto;
  }

  @override
  void update(void Function(RedeemInviteDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RedeemInviteDto build() => _build();

  _$RedeemInviteDto _build() {
    final _$result =
        _$v ??
        _$RedeemInviteDto._(
          phone: BuiltValueNullFieldError.checkNotNull(
            phone,
            r'RedeemInviteDto',
            'phone',
          ),
          code: BuiltValueNullFieldError.checkNotNull(
            code,
            r'RedeemInviteDto',
            'code',
          ),
          password: BuiltValueNullFieldError.checkNotNull(
            password,
            r'RedeemInviteDto',
            'password',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
