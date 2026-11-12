// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_attendance_response_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SyncAttendanceResponseDto extends SyncAttendanceResponseDto {
  @override
  final String date;
  @override
  final bool scheduled;
  @override
  final SessionDto? session;
  @override
  final BuiltList<SyncAttendanceResponseDtoStudentsInner> students;
  @override
  final BuiltList<SyncAttendanceResponseDtoResultsInner> results;

  factory _$SyncAttendanceResponseDto([
    void Function(SyncAttendanceResponseDtoBuilder)? updates,
  ]) => (SyncAttendanceResponseDtoBuilder()..update(updates))._build();

  _$SyncAttendanceResponseDto._({
    required this.date,
    required this.scheduled,
    this.session,
    required this.students,
    required this.results,
  }) : super._();
  @override
  SyncAttendanceResponseDto rebuild(
    void Function(SyncAttendanceResponseDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  SyncAttendanceResponseDtoBuilder toBuilder() =>
      SyncAttendanceResponseDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SyncAttendanceResponseDto &&
        date == other.date &&
        scheduled == other.scheduled &&
        session == other.session &&
        students == other.students &&
        results == other.results;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, scheduled.hashCode);
    _$hash = $jc(_$hash, session.hashCode);
    _$hash = $jc(_$hash, students.hashCode);
    _$hash = $jc(_$hash, results.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SyncAttendanceResponseDto')
          ..add('date', date)
          ..add('scheduled', scheduled)
          ..add('session', session)
          ..add('students', students)
          ..add('results', results))
        .toString();
  }
}

class SyncAttendanceResponseDtoBuilder
    implements
        Builder<SyncAttendanceResponseDto, SyncAttendanceResponseDtoBuilder> {
  _$SyncAttendanceResponseDto? _$v;

  String? _date;
  String? get date => _$this._date;
  set date(String? date) => _$this._date = date;

  bool? _scheduled;
  bool? get scheduled => _$this._scheduled;
  set scheduled(bool? scheduled) => _$this._scheduled = scheduled;

  SessionDtoBuilder? _session;
  SessionDtoBuilder get session => _$this._session ??= SessionDtoBuilder();
  set session(SessionDtoBuilder? session) => _$this._session = session;

  ListBuilder<SyncAttendanceResponseDtoStudentsInner>? _students;
  ListBuilder<SyncAttendanceResponseDtoStudentsInner> get students =>
      _$this._students ??=
          ListBuilder<SyncAttendanceResponseDtoStudentsInner>();
  set students(ListBuilder<SyncAttendanceResponseDtoStudentsInner>? students) =>
      _$this._students = students;

  ListBuilder<SyncAttendanceResponseDtoResultsInner>? _results;
  ListBuilder<SyncAttendanceResponseDtoResultsInner> get results =>
      _$this._results ??= ListBuilder<SyncAttendanceResponseDtoResultsInner>();
  set results(ListBuilder<SyncAttendanceResponseDtoResultsInner>? results) =>
      _$this._results = results;

  SyncAttendanceResponseDtoBuilder() {
    SyncAttendanceResponseDto._defaults(this);
  }

  SyncAttendanceResponseDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _date = $v.date;
      _scheduled = $v.scheduled;
      _session = $v.session?.toBuilder();
      _students = $v.students.toBuilder();
      _results = $v.results.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SyncAttendanceResponseDto other) {
    _$v = other as _$SyncAttendanceResponseDto;
  }

  @override
  void update(void Function(SyncAttendanceResponseDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SyncAttendanceResponseDto build() => _build();

  _$SyncAttendanceResponseDto _build() {
    _$SyncAttendanceResponseDto _$result;
    try {
      _$result =
          _$v ??
          _$SyncAttendanceResponseDto._(
            date: BuiltValueNullFieldError.checkNotNull(
              date,
              r'SyncAttendanceResponseDto',
              'date',
            ),
            scheduled: BuiltValueNullFieldError.checkNotNull(
              scheduled,
              r'SyncAttendanceResponseDto',
              'scheduled',
            ),
            session: _session?.build(),
            students: students.build(),
            results: results.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'session';
        _session?.build();
        _$failedField = 'students';
        students.build();
        _$failedField = 'results';
        results.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'SyncAttendanceResponseDto',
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
