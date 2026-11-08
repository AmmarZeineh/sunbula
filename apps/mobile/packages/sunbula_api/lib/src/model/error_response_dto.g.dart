// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error_response_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ErrorResponseDto extends ErrorResponseDto {
  @override
  final ErrorResponseDtoError error;

  factory _$ErrorResponseDto([
    void Function(ErrorResponseDtoBuilder)? updates,
  ]) => (ErrorResponseDtoBuilder()..update(updates))._build();

  _$ErrorResponseDto._({required this.error}) : super._();
  @override
  ErrorResponseDto rebuild(void Function(ErrorResponseDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ErrorResponseDtoBuilder toBuilder() =>
      ErrorResponseDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ErrorResponseDto && error == other.error;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, error.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'ErrorResponseDto',
    )..add('error', error)).toString();
  }
}

class ErrorResponseDtoBuilder
    implements Builder<ErrorResponseDto, ErrorResponseDtoBuilder> {
  _$ErrorResponseDto? _$v;

  ErrorResponseDtoErrorBuilder? _error;
  ErrorResponseDtoErrorBuilder get error =>
      _$this._error ??= ErrorResponseDtoErrorBuilder();
  set error(ErrorResponseDtoErrorBuilder? error) => _$this._error = error;

  ErrorResponseDtoBuilder() {
    ErrorResponseDto._defaults(this);
  }

  ErrorResponseDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _error = $v.error.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ErrorResponseDto other) {
    _$v = other as _$ErrorResponseDto;
  }

  @override
  void update(void Function(ErrorResponseDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ErrorResponseDto build() => _build();

  _$ErrorResponseDto _build() {
    _$ErrorResponseDto _$result;
    try {
      _$result = _$v ?? _$ErrorResponseDto._(error: error.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'error';
        error.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'ErrorResponseDto',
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
