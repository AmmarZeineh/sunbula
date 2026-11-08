// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_session_response_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TodaySessionResponseDto extends TodaySessionResponseDto {
  @override
  final String date;
  @override
  final bool scheduled;
  @override
  final SessionDto? session;
  @override
  final BuiltList<SyncAttendanceResponseDtoStudentsInner> students;

  factory _$TodaySessionResponseDto([
    void Function(TodaySessionResponseDtoBuilder)? updates,
  ]) => (TodaySessionResponseDtoBuilder()..update(updates))._build();

  _$TodaySessionResponseDto._({
    required this.date,
    required this.scheduled,
    this.session,
    required this.students,
  }) : super._();
  @override
  TodaySessionResponseDto rebuild(
    void Function(TodaySessionResponseDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  TodaySessionResponseDtoBuilder toBuilder() =>
      TodaySessionResponseDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TodaySessionResponseDto &&
        date == other.date &&
        scheduled == other.scheduled &&
        session == other.session &&
        students == other.students;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, scheduled.hashCode);
    _$hash = $jc(_$hash, session.hashCode);
    _$hash = $jc(_$hash, students.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TodaySessionResponseDto')
          ..add('date', date)
          ..add('scheduled', scheduled)
          ..add('session', session)
          ..add('students', students))
        .toString();
  }
}

class TodaySessionResponseDtoBuilder
    implements
        Builder<TodaySessionResponseDto, TodaySessionResponseDtoBuilder> {
  _$TodaySessionResponseDto? _$v;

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

  TodaySessionResponseDtoBuilder() {
    TodaySessionResponseDto._defaults(this);
  }

  TodaySessionResponseDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _date = $v.date;
      _scheduled = $v.scheduled;
      _session = $v.session?.toBuilder();
      _students = $v.students.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TodaySessionResponseDto other) {
    _$v = other as _$TodaySessionResponseDto;
  }

  @override
  void update(void Function(TodaySessionResponseDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TodaySessionResponseDto build() => _build();

  _$TodaySessionResponseDto _build() {
    _$TodaySessionResponseDto _$result;
    try {
      _$result =
          _$v ??
          _$TodaySessionResponseDto._(
            date: BuiltValueNullFieldError.checkNotNull(
              date,
              r'TodaySessionResponseDto',
              'date',
            ),
            scheduled: BuiltValueNullFieldError.checkNotNull(
              scheduled,
              r'TodaySessionResponseDto',
              'scheduled',
            ),
            session: _session?.build(),
            students: students.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'session';
        _session?.build();
        _$failedField = 'students';
        students.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'TodaySessionResponseDto',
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
