// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transfer_code_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TransferCodeDto extends TransferCodeDto {
  @override
  final String code;
  @override
  final String expiresAt;

  factory _$TransferCodeDto([void Function(TransferCodeDtoBuilder)? updates]) =>
      (TransferCodeDtoBuilder()..update(updates))._build();

  _$TransferCodeDto._({required this.code, required this.expiresAt})
    : super._();
  @override
  TransferCodeDto rebuild(void Function(TransferCodeDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TransferCodeDtoBuilder toBuilder() => TransferCodeDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TransferCodeDto &&
        code == other.code &&
        expiresAt == other.expiresAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TransferCodeDto')
          ..add('code', code)
          ..add('expiresAt', expiresAt))
        .toString();
  }
}

class TransferCodeDtoBuilder
    implements Builder<TransferCodeDto, TransferCodeDtoBuilder> {
  _$TransferCodeDto? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _expiresAt;
  String? get expiresAt => _$this._expiresAt;
  set expiresAt(String? expiresAt) => _$this._expiresAt = expiresAt;

  TransferCodeDtoBuilder() {
    TransferCodeDto._defaults(this);
  }

  TransferCodeDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _expiresAt = $v.expiresAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TransferCodeDto other) {
    _$v = other as _$TransferCodeDto;
  }

  @override
  void update(void Function(TransferCodeDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TransferCodeDto build() => _build();

  _$TransferCodeDto _build() {
    final _$result =
        _$v ??
        _$TransferCodeDto._(
          code: BuiltValueNullFieldError.checkNotNull(
            code,
            r'TransferCodeDto',
            'code',
          ),
          expiresAt: BuiltValueNullFieldError.checkNotNull(
            expiresAt,
            r'TransferCodeDto',
            'expiresAt',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
