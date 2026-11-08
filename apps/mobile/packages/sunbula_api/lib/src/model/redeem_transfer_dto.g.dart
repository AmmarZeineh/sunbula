// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'redeem_transfer_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RedeemTransferDto extends RedeemTransferDto {
  @override
  final String code;
  @override
  final String circleId;

  factory _$RedeemTransferDto([
    void Function(RedeemTransferDtoBuilder)? updates,
  ]) => (RedeemTransferDtoBuilder()..update(updates))._build();

  _$RedeemTransferDto._({required this.code, required this.circleId})
    : super._();
  @override
  RedeemTransferDto rebuild(void Function(RedeemTransferDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RedeemTransferDtoBuilder toBuilder() =>
      RedeemTransferDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RedeemTransferDto &&
        code == other.code &&
        circleId == other.circleId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, circleId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RedeemTransferDto')
          ..add('code', code)
          ..add('circleId', circleId))
        .toString();
  }
}

class RedeemTransferDtoBuilder
    implements Builder<RedeemTransferDto, RedeemTransferDtoBuilder> {
  _$RedeemTransferDto? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _circleId;
  String? get circleId => _$this._circleId;
  set circleId(String? circleId) => _$this._circleId = circleId;

  RedeemTransferDtoBuilder() {
    RedeemTransferDto._defaults(this);
  }

  RedeemTransferDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _circleId = $v.circleId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RedeemTransferDto other) {
    _$v = other as _$RedeemTransferDto;
  }

  @override
  void update(void Function(RedeemTransferDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RedeemTransferDto build() => _build();

  _$RedeemTransferDto _build() {
    final _$result =
        _$v ??
        _$RedeemTransferDto._(
          code: BuiltValueNullFieldError.checkNotNull(
            code,
            r'RedeemTransferDto',
            'code',
          ),
          circleId: BuiltValueNullFieldError.checkNotNull(
            circleId,
            r'RedeemTransferDto',
            'circleId',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
