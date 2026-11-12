// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'replayed_student_response_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReplayedStudentResponseDto extends ReplayedStudentResponseDto {
  @override
  final bool replayed;
  @override
  final StudentDto student;
  @override
  final BuiltList<ReplayedStudentResponseDtoInvitesInner> invites;

  factory _$ReplayedStudentResponseDto([
    void Function(ReplayedStudentResponseDtoBuilder)? updates,
  ]) => (ReplayedStudentResponseDtoBuilder()..update(updates))._build();

  _$ReplayedStudentResponseDto._({
    required this.replayed,
    required this.student,
    required this.invites,
  }) : super._();
  @override
  ReplayedStudentResponseDto rebuild(
    void Function(ReplayedStudentResponseDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  ReplayedStudentResponseDtoBuilder toBuilder() =>
      ReplayedStudentResponseDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReplayedStudentResponseDto &&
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
    return (newBuiltValueToStringHelper(r'ReplayedStudentResponseDto')
          ..add('replayed', replayed)
          ..add('student', student)
          ..add('invites', invites))
        .toString();
  }
}

class ReplayedStudentResponseDtoBuilder
    implements
        Builder<ReplayedStudentResponseDto, ReplayedStudentResponseDtoBuilder> {
  _$ReplayedStudentResponseDto? _$v;

  bool? _replayed;
  bool? get replayed => _$this._replayed;
  set replayed(bool? replayed) => _$this._replayed = replayed;

  StudentDtoBuilder? _student;
  StudentDtoBuilder get student => _$this._student ??= StudentDtoBuilder();
  set student(StudentDtoBuilder? student) => _$this._student = student;

  ListBuilder<ReplayedStudentResponseDtoInvitesInner>? _invites;
  ListBuilder<ReplayedStudentResponseDtoInvitesInner> get invites =>
      _$this._invites ??= ListBuilder<ReplayedStudentResponseDtoInvitesInner>();
  set invites(ListBuilder<ReplayedStudentResponseDtoInvitesInner>? invites) =>
      _$this._invites = invites;

  ReplayedStudentResponseDtoBuilder() {
    ReplayedStudentResponseDto._defaults(this);
  }

  ReplayedStudentResponseDtoBuilder get _$this {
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
  void replace(ReplayedStudentResponseDto other) {
    _$v = other as _$ReplayedStudentResponseDto;
  }

  @override
  void update(void Function(ReplayedStudentResponseDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReplayedStudentResponseDto build() => _build();

  _$ReplayedStudentResponseDto _build() {
    _$ReplayedStudentResponseDto _$result;
    try {
      _$result =
          _$v ??
          _$ReplayedStudentResponseDto._(
            replayed: BuiltValueNullFieldError.checkNotNull(
              replayed,
              r'ReplayedStudentResponseDto',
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
          r'ReplayedStudentResponseDto',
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
