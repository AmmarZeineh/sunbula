// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'move_student_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MoveStudentDto extends MoveStudentDto {
  @override
  final String circleId;

  factory _$MoveStudentDto([void Function(MoveStudentDtoBuilder)? updates]) =>
      (MoveStudentDtoBuilder()..update(updates))._build();

  _$MoveStudentDto._({required this.circleId}) : super._();
  @override
  MoveStudentDto rebuild(void Function(MoveStudentDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MoveStudentDtoBuilder toBuilder() => MoveStudentDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MoveStudentDto && circleId == other.circleId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, circleId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'MoveStudentDto',
    )..add('circleId', circleId)).toString();
  }
}

class MoveStudentDtoBuilder
    implements Builder<MoveStudentDto, MoveStudentDtoBuilder> {
  _$MoveStudentDto? _$v;

  String? _circleId;
  String? get circleId => _$this._circleId;
  set circleId(String? circleId) => _$this._circleId = circleId;

  MoveStudentDtoBuilder() {
    MoveStudentDto._defaults(this);
  }

  MoveStudentDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _circleId = $v.circleId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MoveStudentDto other) {
    _$v = other as _$MoveStudentDto;
  }

  @override
  void update(void Function(MoveStudentDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MoveStudentDto build() => _build();

  _$MoveStudentDto _build() {
    final _$result =
        _$v ??
        _$MoveStudentDto._(
          circleId: BuiltValueNullFieldError.checkNotNull(
            circleId,
            r'MoveStudentDto',
            'circleId',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
