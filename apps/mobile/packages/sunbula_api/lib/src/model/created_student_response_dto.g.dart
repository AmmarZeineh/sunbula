// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'created_student_response_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CreatedStudentResponseDto extends CreatedStudentResponseDto {
  @override
  final bool replayed;
  @override
  final StudentDto student;
  @override
  final BuiltList<CreatedStudentResponseDtoInvitesInner> invites;

  factory _$CreatedStudentResponseDto([
    void Function(CreatedStudentResponseDtoBuilder)? updates,
  ]) => (CreatedStudentResponseDtoBuilder()..update(updates))._build();

  _$CreatedStudentResponseDto._({
    required this.replayed,
    required this.student,
    required this.invites,
  }) : super._();
  @override
  CreatedStudentResponseDto rebuild(
    void Function(CreatedStudentResponseDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  CreatedStudentResponseDtoBuilder toBuilder() =>
      CreatedStudentResponseDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CreatedStudentResponseDto &&
        replayed == other.replayed &&
        student == other.student &&
        invites == other.invites;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, replayed.hashCode);
    _$hash = $jc(_$hash, student.hashCode);
    _$hash = $jc(_$hash, invites.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CreatedStudentResponseDto')
          ..add('replayed', replayed)
          ..add('student', student)
          ..add('invites', invites))
        .toString();
  }
}

class CreatedStudentResponseDtoBuilder
    implements
        Builder<CreatedStudentResponseDto, CreatedStudentResponseDtoBuilder> {
  _$CreatedStudentResponseDto? _$v;

  bool? _replayed;
  bool? get replayed => _$this._replayed;
  set replayed(bool? replayed) => _$this._replayed = replayed;

  StudentDtoBuilder? _student;
  StudentDtoBuilder get student => _$this._student ??= StudentDtoBuilder();
  set student(StudentDtoBuilder? student) => _$this._student = student;

  ListBuilder<CreatedStudentResponseDtoInvitesInner>? _invites;
  ListBuilder<CreatedStudentResponseDtoInvitesInner> get invites =>
      _$this._invites ??= ListBuilder<CreatedStudentResponseDtoInvitesInner>();
  set invites(ListBuilder<CreatedStudentResponseDtoInvitesInner>? invites) =>
      _$this._invites = invites;

  CreatedStudentResponseDtoBuilder() {
    CreatedStudentResponseDto._defaults(this);
  }

  CreatedStudentResponseDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _replayed = $v.replayed;
      _student = $v.student.toBuilder();
      _invites = $v.invites.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CreatedStudentResponseDto other) {
    _$v = other as _$CreatedStudentResponseDto;
  }

  @override
  void update(void Function(CreatedStudentResponseDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CreatedStudentResponseDto build() => _build();

  _$CreatedStudentResponseDto _build() {
    _$CreatedStudentResponseDto _$result;
    try {
      _$result =
          _$v ??
          _$CreatedStudentResponseDto._(
            replayed: BuiltValueNullFieldError.checkNotNull(
              replayed,
              r'CreatedStudentResponseDto',
              'replayed',
            ),
            student: student.build(),
            invites: invites.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'student';
        student.build();
        _$failedField = 'invites';
        invites.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'CreatedStudentResponseDto',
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
