// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error_response_dto_error.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ErrorResponseDtoError extends ErrorResponseDtoError {
  @override
  final String code;
  @override
  final String message;

  factory _$ErrorResponseDtoError([
    void Function(ErrorResponseDtoErrorBuilder)? updates,
  ]) => (ErrorResponseDtoErrorBuilder()..update(updates))._build();

  _$ErrorResponseDtoError._({required this.code, required this.message})
    : super._();
  @override
  ErrorResponseDtoError rebuild(
    void Function(ErrorResponseDtoErrorBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  ErrorResponseDtoErrorBuilder toBuilder() =>
      ErrorResponseDtoErrorBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ErrorResponseDtoError &&
        code == other.code &&
        message == other.message;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ErrorResponseDtoError')
          ..add('code', code)
          ..add('message', message))
        .toString();
  }
}

class ErrorResponseDtoErrorBuilder
    implements Builder<ErrorResponseDtoError, ErrorResponseDtoErrorBuilder> {
  _$ErrorResponseDtoError? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  ErrorResponseDtoErrorBuilder() {
    ErrorResponseDtoError._defaults(this);
  }

  ErrorResponseDtoErrorBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ErrorResponseDtoError other) {
    _$v = other as _$ErrorResponseDtoError;
  }

  @override
  void update(void Function(ErrorResponseDtoErrorBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ErrorResponseDtoError build() => _build();

  _$ErrorResponseDtoError _build() {
    final _$result =
        _$v ??
        _$ErrorResponseDtoError._(
          code: BuiltValueNullFieldError.checkNotNull(
            code,
            r'ErrorResponseDtoError',
            'code',
          ),
          message: BuiltValueNullFieldError.checkNotNull(
            message,
            r'ErrorResponseDtoError',
            'message',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
