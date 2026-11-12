// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reactivate_student_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReactivateStudentDto extends ReactivateStudentDto {
  @override
  final String circleId;

  factory _$ReactivateStudentDto([
    void Function(ReactivateStudentDtoBuilder)? updates,
  ]) => (ReactivateStudentDtoBuilder()..update(updates))._build();

  _$ReactivateStudentDto._({required this.circleId}) : super._();
  @override
  ReactivateStudentDto rebuild(
    void Function(ReactivateStudentDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  ReactivateStudentDtoBuilder toBuilder() =>
      ReactivateStudentDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReactivateStudentDto && circleId == other.circleId;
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
      r'ReactivateStudentDto',
    )..add('circleId', circleId)).toString();
  }
}

class ReactivateStudentDtoBuilder
    implements Builder<ReactivateStudentDto, ReactivateStudentDtoBuilder> {
  _$ReactivateStudentDto? _$v;

  String? _circleId;
  String? get circleId => _$this._circleId;
  set circleId(String? circleId) => _$this._circleId = circleId;

  ReactivateStudentDtoBuilder() {
    ReactivateStudentDto._defaults(this);
  }

  ReactivateStudentDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _circleId = $v.circleId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReactivateStudentDto other) {
    _$v = other as _$ReactivateStudentDto;
  }

  @override
  void update(void Function(ReactivateStudentDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReactivateStudentDto build() => _build();

  _$ReactivateStudentDto _build() {
    final _$result =
        _$v ??
        _$ReactivateStudentDto._(
          circleId: BuiltValueNullFieldError.checkNotNull(
            circleId,
            r'ReactivateStudentDto',
            'circleId',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
