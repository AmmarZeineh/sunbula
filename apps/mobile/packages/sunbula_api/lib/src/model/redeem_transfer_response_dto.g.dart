// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'redeem_transfer_response_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RedeemTransferResponseDto extends RedeemTransferResponseDto {
  @override
  final StudentDto student;

  factory _$RedeemTransferResponseDto([
    void Function(RedeemTransferResponseDtoBuilder)? updates,
  ]) => (RedeemTransferResponseDtoBuilder()..update(updates))._build();

  _$RedeemTransferResponseDto._({required this.student}) : super._();
  @override
  RedeemTransferResponseDto rebuild(
    void Function(RedeemTransferResponseDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  RedeemTransferResponseDtoBuilder toBuilder() =>
      RedeemTransferResponseDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RedeemTransferResponseDto && student == other.student;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, student.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'RedeemTransferResponseDto',
    )..add('student', student)).toString();
  }
}

class RedeemTransferResponseDtoBuilder
    implements
        Builder<RedeemTransferResponseDto, RedeemTransferResponseDtoBuilder> {
  _$RedeemTransferResponseDto? _$v;

  StudentDtoBuilder? _student;
  StudentDtoBuilder get student => _$this._student ??= StudentDtoBuilder();
  set student(StudentDtoBuilder? student) => _$this._student = student;

  RedeemTransferResponseDtoBuilder() {
    RedeemTransferResponseDto._defaults(this);
  }

  RedeemTransferResponseDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _student = $v.student.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RedeemTransferResponseDto other) {
    _$v = other as _$RedeemTransferResponseDto;
  }

  @override
  void update(void Function(RedeemTransferResponseDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RedeemTransferResponseDto build() => _build();

  _$RedeemTransferResponseDto _build() {
    _$RedeemTransferResponseDto _$result;
    try {
      _$result = _$v ?? _$RedeemTransferResponseDto._(student: student.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'student';
        student.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'RedeemTransferResponseDto',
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
