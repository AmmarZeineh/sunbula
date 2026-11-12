// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_attendance_entry_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const StudentAttendanceEntryDtoStatusEnum
_$studentAttendanceEntryDtoStatusEnum_PRESENT =
    const StudentAttendanceEntryDtoStatusEnum._('PRESENT');
const StudentAttendanceEntryDtoStatusEnum
_$studentAttendanceEntryDtoStatusEnum_ABSENT =
    const StudentAttendanceEntryDtoStatusEnum._('ABSENT');
const StudentAttendanceEntryDtoStatusEnum
_$studentAttendanceEntryDtoStatusEnum_LATE =
    const StudentAttendanceEntryDtoStatusEnum._('LATE');
const StudentAttendanceEntryDtoStatusEnum
_$studentAttendanceEntryDtoStatusEnum_EXCUSED =
    const StudentAttendanceEntryDtoStatusEnum._('EXCUSED');

StudentAttendanceEntryDtoStatusEnum
_$studentAttendanceEntryDtoStatusEnumValueOf(String name) {
  switch (name) {
    case 'PRESENT':
      return _$studentAttendanceEntryDtoStatusEnum_PRESENT;
    case 'ABSENT':
      return _$studentAttendanceEntryDtoStatusEnum_ABSENT;
    case 'LATE':
      return _$studentAttendanceEntryDtoStatusEnum_LATE;
    case 'EXCUSED':
      return _$studentAttendanceEntryDtoStatusEnum_EXCUSED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentAttendanceEntryDtoStatusEnum>
_$studentAttendanceEntryDtoStatusEnumValues =
    BuiltSet<StudentAttendanceEntryDtoStatusEnum>(
      const <StudentAttendanceEntryDtoStatusEnum>[
        _$studentAttendanceEntryDtoStatusEnum_PRESENT,
        _$studentAttendanceEntryDtoStatusEnum_ABSENT,
        _$studentAttendanceEntryDtoStatusEnum_LATE,
        _$studentAttendanceEntryDtoStatusEnum_EXCUSED,
      ],
    );

const StudentAttendanceEntryDtoKindEnum
_$studentAttendanceEntryDtoKindEnum_SCHEDULED =
    const StudentAttendanceEntryDtoKindEnum._('SCHEDULED');
const StudentAttendanceEntryDtoKindEnum
_$studentAttendanceEntryDtoKindEnum_EXTRA =
    const StudentAttendanceEntryDtoKindEnum._('EXTRA');

StudentAttendanceEntryDtoKindEnum _$studentAttendanceEntryDtoKindEnumValueOf(
  String name,
) {
  switch (name) {
    case 'SCHEDULED':
      return _$studentAttendanceEntryDtoKindEnum_SCHEDULED;
    case 'EXTRA':
      return _$studentAttendanceEntryDtoKindEnum_EXTRA;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentAttendanceEntryDtoKindEnum>
_$studentAttendanceEntryDtoKindEnumValues =
    BuiltSet<StudentAttendanceEntryDtoKindEnum>(
      const <StudentAttendanceEntryDtoKindEnum>[
        _$studentAttendanceEntryDtoKindEnum_SCHEDULED,
        _$studentAttendanceEntryDtoKindEnum_EXTRA,
      ],
    );

Serializer<StudentAttendanceEntryDtoStatusEnum>
_$studentAttendanceEntryDtoStatusEnumSerializer =
    _$StudentAttendanceEntryDtoStatusEnumSerializer();
Serializer<StudentAttendanceEntryDtoKindEnum>
_$studentAttendanceEntryDtoKindEnumSerializer =
    _$StudentAttendanceEntryDtoKindEnumSerializer();

class _$StudentAttendanceEntryDtoStatusEnumSerializer
    implements PrimitiveSerializer<StudentAttendanceEntryDtoStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'PRESENT': 'PRESENT',
    'ABSENT': 'ABSENT',
    'LATE': 'LATE',
    'EXCUSED': 'EXCUSED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'PRESENT': 'PRESENT',
    'ABSENT': 'ABSENT',
    'LATE': 'LATE',
    'EXCUSED': 'EXCUSED',
  };

  @override
  final Iterable<Type> types = const <Type>[
    StudentAttendanceEntryDtoStatusEnum,
  ];
  @override
  final String wireName = 'StudentAttendanceEntryDtoStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    StudentAttendanceEntryDtoStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  StudentAttendanceEntryDtoStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => StudentAttendanceEntryDtoStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$StudentAttendanceEntryDtoKindEnumSerializer
    implements PrimitiveSerializer<StudentAttendanceEntryDtoKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'SCHEDULED': 'SCHEDULED',
    'EXTRA': 'EXTRA',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'SCHEDULED': 'SCHEDULED',
    'EXTRA': 'EXTRA',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentAttendanceEntryDtoKindEnum];
  @override
  final String wireName = 'StudentAttendanceEntryDtoKindEnum';

  @override
  Object serialize(
    Serializers serializers,
    StudentAttendanceEntryDtoKindEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  StudentAttendanceEntryDtoKindEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => StudentAttendanceEntryDtoKindEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$StudentAttendanceEntryDto extends StudentAttendanceEntryDto {
  @override
  final String id;
  @override
  final String sessionId;
  @override
  final String studentId;
  @override
  final String mosqueId;
  @override
  final StudentAttendanceEntryDtoStatusEnum status;
  @override
  final String recordedBy;
  @override
  final String recordedAt;
  @override
  final String updatedAt;
  @override
  final String circleId;
  @override
  final String date;
  @override
  final StudentAttendanceEntryDtoKindEnum kind;

  factory _$StudentAttendanceEntryDto([
    void Function(StudentAttendanceEntryDtoBuilder)? updates,
  ]) => (StudentAttendanceEntryDtoBuilder()..update(updates))._build();

  _$StudentAttendanceEntryDto._({
    required this.id,
    required this.sessionId,
    required this.studentId,
    required this.mosqueId,
    required this.status,
    required this.recordedBy,
    required this.recordedAt,
    required this.updatedAt,
    required this.circleId,
    required this.date,
    required this.kind,
  }) : super._();
  @override
  StudentAttendanceEntryDto rebuild(
    void Function(StudentAttendanceEntryDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  StudentAttendanceEntryDtoBuilder toBuilder() =>
      StudentAttendanceEntryDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StudentAttendanceEntryDto &&
        id == other.id &&
        sessionId == other.sessionId &&
        studentId == other.studentId &&
        mosqueId == other.mosqueId &&
        status == other.status &&
        recordedBy == other.recordedBy &&
        recordedAt == other.recordedAt &&
        updatedAt == other.updatedAt &&
        circleId == other.circleId &&
        date == other.date &&
        kind == other.kind;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, sessionId.hashCode);
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jc(_$hash, mosqueId.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, recordedBy.hashCode);
    _$hash = $jc(_$hash, recordedAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jc(_$hash, circleId.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StudentAttendanceEntryDto')
          ..add('id', id)
          ..add('sessionId', sessionId)
          ..add('studentId', studentId)
          ..add('mosqueId', mosqueId)
          ..add('status', status)
          ..add('recordedBy', recordedBy)
          ..add('recordedAt', recordedAt)
          ..add('updatedAt', updatedAt)
          ..add('circleId', circleId)
          ..add('date', date)
          ..add('kind', kind))
        .toString();
  }
}

class StudentAttendanceEntryDtoBuilder
    implements
        Builder<StudentAttendanceEntryDto, StudentAttendanceEntryDtoBuilder> {
  _$StudentAttendanceEntryDto? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _sessionId;
  String? get sessionId => _$this._sessionId;
  set sessionId(String? sessionId) => _$this._sessionId = sessionId;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  String? _mosqueId;
  String? get mosqueId => _$this._mosqueId;
  set mosqueId(String? mosqueId) => _$this._mosqueId = mosqueId;

  StudentAttendanceEntryDtoStatusEnum? _status;
  StudentAttendanceEntryDtoStatusEnum? get status => _$this._status;
  set status(StudentAttendanceEntryDtoStatusEnum? status) =>
      _$this._status = status;

  String? _recordedBy;
  String? get recordedBy => _$this._recordedBy;
  set recordedBy(String? recordedBy) => _$this._recordedBy = recordedBy;

  String? _recordedAt;
  String? get recordedAt => _$this._recordedAt;
  set recordedAt(String? recordedAt) => _$this._recordedAt = recordedAt;

  String? _updatedAt;
  String? get updatedAt => _$this._updatedAt;
  set updatedAt(String? updatedAt) => _$this._updatedAt = updatedAt;

  String? _circleId;
  String? get circleId => _$this._circleId;
  set circleId(String? circleId) => _$this._circleId = circleId;

  String? _date;
  String? get date => _$this._date;
  set date(String? date) => _$this._date = date;

  StudentAttendanceEntryDtoKindEnum? _kind;
  StudentAttendanceEntryDtoKindEnum? get kind => _$this._kind;
  set kind(StudentAttendanceEntryDtoKindEnum? kind) => _$this._kind = kind;

  StudentAttendanceEntryDtoBuilder() {
    StudentAttendanceEntryDto._defaults(this);
  }

  StudentAttendanceEntryDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _sessionId = $v.sessionId;
      _studentId = $v.studentId;
      _mosqueId = $v.mosqueId;
      _status = $v.status;
      _recordedBy = $v.recordedBy;
      _recordedAt = $v.recordedAt;
      _updatedAt = $v.updatedAt;
      _circleId = $v.circleId;
      _date = $v.date;
      _kind = $v.kind;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StudentAttendanceEntryDto other) {
    _$v = other as _$StudentAttendanceEntryDto;
  }

  @override
  void update(void Function(StudentAttendanceEntryDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StudentAttendanceEntryDto build() => _build();

  _$StudentAttendanceEntryDto _build() {
    final _$result =
        _$v ??
        _$StudentAttendanceEntryDto._(
          id: BuiltValueNullFieldError.checkNotNull(
            id,
            r'StudentAttendanceEntryDto',
            'id',
          ),
          sessionId: BuiltValueNullFieldError.checkNotNull(
            sessionId,
            r'StudentAttendanceEntryDto',
            'sessionId',
          ),
          studentId: BuiltValueNullFieldError.checkNotNull(
            studentId,
            r'StudentAttendanceEntryDto',
            'studentId',
          ),
          mosqueId: BuiltValueNullFieldError.checkNotNull(
            mosqueId,
            r'StudentAttendanceEntryDto',
            'mosqueId',
          ),
          status: BuiltValueNullFieldError.checkNotNull(
            status,
            r'StudentAttendanceEntryDto',
            'status',
          ),
          recordedBy: BuiltValueNullFieldError.checkNotNull(
            recordedBy,
            r'StudentAttendanceEntryDto',
            'recordedBy',
          ),
          recordedAt: BuiltValueNullFieldError.checkNotNull(
            recordedAt,
            r'StudentAttendanceEntryDto',
            'recordedAt',
          ),
          updatedAt: BuiltValueNullFieldError.checkNotNull(
            updatedAt,
            r'StudentAttendanceEntryDto',
            'updatedAt',
          ),
          circleId: BuiltValueNullFieldError.checkNotNull(
            circleId,
            r'StudentAttendanceEntryDto',
            'circleId',
          ),
          date: BuiltValueNullFieldError.checkNotNull(
            date,
            r'StudentAttendanceEntryDto',
            'date',
          ),
          kind: BuiltValueNullFieldError.checkNotNull(
            kind,
            r'StudentAttendanceEntryDto',
            'kind',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
