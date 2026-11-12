// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'issued_invite_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$IssuedInviteDto extends IssuedInviteDto {
  @override
  final String code;
  @override
  final String expiresAt;
  @override
  final String whatsappUrl;
  @override
  final String message;

  factory _$IssuedInviteDto([void Function(IssuedInviteDtoBuilder)? updates]) =>
      (IssuedInviteDtoBuilder()..update(updates))._build();

  _$IssuedInviteDto._({
    required this.code,
    required this.expiresAt,
    required this.whatsappUrl,
    required this.message,
  }) : super._();
  @override
  IssuedInviteDto rebuild(void Function(IssuedInviteDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IssuedInviteDtoBuilder toBuilder() => IssuedInviteDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is IssuedInviteDto &&
        code == other.code &&
        expiresAt == other.expiresAt &&
        whatsappUrl == other.whatsappUrl &&
        message == other.message;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jc(_$hash, whatsappUrl.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'IssuedInviteDto')
          ..add('code', code)
          ..add('expiresAt', expiresAt)
          ..add('whatsappUrl', whatsappUrl)
          ..add('message', message))
        .toString();
  }
}

class IssuedInviteDtoBuilder
    implements Builder<IssuedInviteDto, IssuedInviteDtoBuilder> {
  _$IssuedInviteDto? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _expiresAt;
  String? get expiresAt => _$this._expiresAt;
  set expiresAt(String? expiresAt) => _$this._expiresAt = expiresAt;

  String? _whatsappUrl;
  String? get whatsappUrl => _$this._whatsappUrl;
  set whatsappUrl(String? whatsappUrl) => _$this._whatsappUrl = whatsappUrl;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  IssuedInviteDtoBuilder() {
    IssuedInviteDto._defaults(this);
  }

  IssuedInviteDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _expiresAt = $v.expiresAt;
      _whatsappUrl = $v.whatsappUrl;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(IssuedInviteDto other) {
    _$v = other as _$IssuedInviteDto;
  }

  @override
  void update(void Function(IssuedInviteDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  IssuedInviteDto build() => _build();

  _$IssuedInviteDto _build() {
    final _$result =
        _$v ??
        _$IssuedInviteDto._(
          code: BuiltValueNullFieldError.checkNotNull(
            code,
            r'IssuedInviteDto',
            'code',
          ),
          expiresAt: BuiltValueNullFieldError.checkNotNull(
            expiresAt,
            r'IssuedInviteDto',
            'expiresAt',
          ),
          whatsappUrl: BuiltValueNullFieldError.checkNotNull(
            whatsappUrl,
            r'IssuedInviteDto',
            'whatsappUrl',
          ),
          message: BuiltValueNullFieldError.checkNotNull(
            message,
            r'IssuedInviteDto',
            'message',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
