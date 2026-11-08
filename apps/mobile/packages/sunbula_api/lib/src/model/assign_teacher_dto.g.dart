// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assign_teacher_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssignTeacherDto extends AssignTeacherDto {
  @override
  final String teacherPhone;
  @override
  final String teacherName;

  factory _$AssignTeacherDto([
    void Function(AssignTeacherDtoBuilder)? updates,
  ]) => (AssignTeacherDtoBuilder()..update(updates))._build();

  _$AssignTeacherDto._({required this.teacherPhone, required this.teacherName})
    : super._();
  @override
  AssignTeacherDto rebuild(void Function(AssignTeacherDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssignTeacherDtoBuilder toBuilder() =>
      AssignTeacherDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssignTeacherDto &&
        teacherPhone == other.teacherPhone &&
        teacherName == other.teacherName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, teacherPhone.hashCode);
    _$hash = $jc(_$hash, teacherName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssignTeacherDto')
          ..add('teacherPhone', teacherPhone)
          ..add('teacherName', teacherName))
        .toString();
  }
}

class AssignTeacherDtoBuilder
    implements Builder<AssignTeacherDto, AssignTeacherDtoBuilder> {
  _$AssignTeacherDto? _$v;

  String? _teacherPhone;
  String? get teacherPhone => _$this._teacherPhone;
  set teacherPhone(String? teacherPhone) => _$this._teacherPhone = teacherPhone;

  String? _teacherName;
  String? get teacherName => _$this._teacherName;
  set teacherName(String? teacherName) => _$this._teacherName = teacherName;

  AssignTeacherDtoBuilder() {
    AssignTeacherDto._defaults(this);
  }

  AssignTeacherDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _teacherPhone = $v.teacherPhone;
      _teacherName = $v.teacherName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssignTeacherDto other) {
    _$v = other as _$AssignTeacherDto;
  }

  @override
  void update(void Function(AssignTeacherDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssignTeacherDto build() => _build();

  _$AssignTeacherDto _build() {
    final _$result =
        _$v ??
        _$AssignTeacherDto._(
          teacherPhone: BuiltValueNullFieldError.checkNotNull(
            teacherPhone,
            r'AssignTeacherDto',
            'teacherPhone',
          ),
          teacherName: BuiltValueNullFieldError.checkNotNull(
            teacherName,
            r'AssignTeacherDto',
            'teacherName',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
