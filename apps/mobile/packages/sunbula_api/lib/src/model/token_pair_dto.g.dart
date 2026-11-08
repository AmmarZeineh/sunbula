// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'token_pair_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TokenPairDto extends TokenPairDto {
  @override
  final String accessToken;
  @override
  final String refreshToken;

  factory _$TokenPairDto([void Function(TokenPairDtoBuilder)? updates]) =>
      (TokenPairDtoBuilder()..update(updates))._build();

  _$TokenPairDto._({required this.accessToken, required this.refreshToken})
    : super._();
  @override
  TokenPairDto rebuild(void Function(TokenPairDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TokenPairDtoBuilder toBuilder() => TokenPairDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TokenPairDto &&
        accessToken == other.accessToken &&
        refreshToken == other.refreshToken;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accessToken.hashCode);
    _$hash = $jc(_$hash, refreshToken.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TokenPairDto')
          ..add('accessToken', accessToken)
          ..add('refreshToken', refreshToken))
        .toString();
  }
}

class TokenPairDtoBuilder
    implements Builder<TokenPairDto, TokenPairDtoBuilder> {
  _$TokenPairDto? _$v;

  String? _accessToken;
  String? get accessToken => _$this._accessToken;
  set accessToken(String? accessToken) => _$this._accessToken = accessToken;

  String? _refreshToken;
  String? get refreshToken => _$this._refreshToken;
  set refreshToken(String? refreshToken) => _$this._refreshToken = refreshToken;

  TokenPairDtoBuilder() {
    TokenPairDto._defaults(this);
  }

  TokenPairDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accessToken = $v.accessToken;
      _refreshToken = $v.refreshToken;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TokenPairDto other) {
    _$v = other as _$TokenPairDto;
  }

  @override
  void update(void Function(TokenPairDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TokenPairDto build() => _build();

  _$TokenPairDto _build() {
    final _$result =
        _$v ??
        _$TokenPairDto._(
          accessToken: BuiltValueNullFieldError.checkNotNull(
            accessToken,
            r'TokenPairDto',
            'accessToken',
          ),
          refreshToken: BuiltValueNullFieldError.checkNotNull(
            refreshToken,
            r'TokenPairDto',
            'refreshToken',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
