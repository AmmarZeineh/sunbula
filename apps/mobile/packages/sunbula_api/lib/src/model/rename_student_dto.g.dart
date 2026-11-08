// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rename_student_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RenameStudentDto extends RenameStudentDto {
  @override
  final String fullName;

  factory _$RenameStudentDto([
    void Function(RenameStudentDtoBuilder)? updates,
  ]) => (RenameStudentDtoBuilder()..update(updates))._build();

  _$RenameStudentDto._({required this.fullName}) : super._();
  @override
  RenameStudentDto rebuild(void Function(RenameStudentDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RenameStudentDtoBuilder toBuilder() =>
      RenameStudentDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RenameStudentDto && fullName == other.fullName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, fullName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'RenameStudentDto',
    )..add('fullName', fullName)).toString();
  }
}

class RenameStudentDtoBuilder
    implements Builder<RenameStudentDto, RenameStudentDtoBuilder> {
  _$RenameStudentDto? _$v;

  String? _fullName;
  String? get fullName => _$this._fullName;
  set fullName(String? fullName) => _$this._fullName = fullName;

  RenameStudentDtoBuilder() {
    RenameStudentDto._defaults(this);
  }

  RenameStudentDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _fullName = $v.fullName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RenameStudentDto other) {
    _$v = other as _$RenameStudentDto;
  }

  @override
  void update(void Function(RenameStudentDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RenameStudentDto build() => _build();

  _$RenameStudentDto _build() {
    final _$result =
        _$v ??
        _$RenameStudentDto._(
          fullName: BuiltValueNullFieldError.checkNotNull(
            fullName,
            r'RenameStudentDto',
            'fullName',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
