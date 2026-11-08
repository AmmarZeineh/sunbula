// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const StudentDtoGenderEnum _$studentDtoGenderEnum_MALE =
    const StudentDtoGenderEnum._('MALE');
const StudentDtoGenderEnum _$studentDtoGenderEnum_FEMALE =
    const StudentDtoGenderEnum._('FEMALE');

StudentDtoGenderEnum _$studentDtoGenderEnumValueOf(String name) {
  switch (name) {
    case 'MALE':
      return _$studentDtoGenderEnum_MALE;
    case 'FEMALE':
      return _$studentDtoGenderEnum_FEMALE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentDtoGenderEnum> _$studentDtoGenderEnumValues =
    BuiltSet<StudentDtoGenderEnum>(const <StudentDtoGenderEnum>[
      _$studentDtoGenderEnum_MALE,
      _$studentDtoGenderEnum_FEMALE,
    ]);

const StudentDtoStatusEnum _$studentDtoStatusEnum_ACTIVE =
    const StudentDtoStatusEnum._('ACTIVE');
const StudentDtoStatusEnum _$studentDtoStatusEnum_INACTIVE =
    const StudentDtoStatusEnum._('INACTIVE');

StudentDtoStatusEnum _$studentDtoStatusEnumValueOf(String name) {
  switch (name) {
    case 'ACTIVE':
      return _$studentDtoStatusEnum_ACTIVE;
    case 'INACTIVE':
      return _$studentDtoStatusEnum_INACTIVE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentDtoStatusEnum> _$studentDtoStatusEnumValues =
    BuiltSet<StudentDtoStatusEnum>(const <StudentDtoStatusEnum>[
      _$studentDtoStatusEnum_ACTIVE,
      _$studentDtoStatusEnum_INACTIVE,
    ]);

Serializer<StudentDtoGenderEnum> _$studentDtoGenderEnumSerializer =
    _$StudentDtoGenderEnumSerializer();
Serializer<StudentDtoStatusEnum> _$studentDtoStatusEnumSerializer =
    _$StudentDtoStatusEnumSerializer();

class _$StudentDtoGenderEnumSerializer
    implements PrimitiveSerializer<StudentDtoGenderEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'MALE': 'MALE',
    'FEMALE': 'FEMALE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'MALE': 'MALE',
    'FEMALE': 'FEMALE',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentDtoGenderEnum];
  @override
  final String wireName = 'StudentDtoGenderEnum';

  @override
  Object serialize(
    Serializers serializers,
    StudentDtoGenderEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  StudentDtoGenderEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => StudentDtoGenderEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$StudentDtoStatusEnumSerializer
    implements PrimitiveSerializer<StudentDtoStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ACTIVE': 'ACTIVE',
    'INACTIVE': 'INACTIVE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ACTIVE': 'ACTIVE',
    'INACTIVE': 'INACTIVE',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentDtoStatusEnum];
  @override
  final String wireName = 'StudentDtoStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    StudentDtoStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  StudentDtoStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => StudentDtoStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$StudentDto extends StudentDto {
  @override
  final String id;
  @override
  final String fullName;
  @override
  final StudentDtoGenderEnum? gender;
  @override
  final StudentDtoStatusEnum status;
  @override
  final String? currentCircleId;
  @override
  final String currentMosqueId;
  @override
  final String createdAt;

  factory _$StudentDto([void Function(StudentDtoBuilder)? updates]) =>
      (StudentDtoBuilder()..update(updates))._build();

  _$StudentDto._({
    required this.id,
    required this.fullName,
    this.gender,
    required this.status,
    this.currentCircleId,
    required this.currentMosqueId,
    required this.createdAt,
  }) : super._();
  @override
  StudentDto rebuild(void Function(StudentDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StudentDtoBuilder toBuilder() => StudentDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StudentDto &&
        id == other.id &&
        fullName == other.fullName &&
        gender == other.gender &&
        status == other.status &&
        currentCircleId == other.currentCircleId &&
        currentMosqueId == other.currentMosqueId &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, fullName.hashCode);
    _$hash = $jc(_$hash, gender.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, currentCircleId.hashCode);
    _$hash = $jc(_$hash, currentMosqueId.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StudentDto')
          ..add('id', id)
          ..add('fullName', fullName)
          ..add('gender', gender)
          ..add('status', status)
          ..add('currentCircleId', currentCircleId)
          ..add('currentMosqueId', currentMosqueId)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class StudentDtoBuilder implements Builder<StudentDto, StudentDtoBuilder> {
  _$StudentDto? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _fullName;
  String? get fullName => _$this._fullName;
  set fullName(String? fullName) => _$this._fullName = fullName;

  StudentDtoGenderEnum? _gender;
  StudentDtoGenderEnum? get gender => _$this._gender;
  set gender(StudentDtoGenderEnum? gender) => _$this._gender = gender;

  StudentDtoStatusEnum? _status;
  StudentDtoStatusEnum? get status => _$this._status;
  set status(StudentDtoStatusEnum? status) => _$this._status = status;

  String? _currentCircleId;
  String? get currentCircleId => _$this._currentCircleId;
  set currentCircleId(String? currentCircleId) =>
      _$this._currentCircleId = currentCircleId;

  String? _currentMosqueId;
  String? get currentMosqueId => _$this._currentMosqueId;
  set currentMosqueId(String? currentMosqueId) =>
      _$this._currentMosqueId = currentMosqueId;

  String? _createdAt;
  String? get createdAt => _$this._createdAt;
  set createdAt(String? createdAt) => _$this._createdAt = createdAt;

  StudentDtoBuilder() {
    StudentDto._defaults(this);
  }

  StudentDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _fullName = $v.fullName;
      _gender = $v.gender;
      _status = $v.status;
      _currentCircleId = $v.currentCircleId;
      _currentMosqueId = $v.currentMosqueId;
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StudentDto other) {
    _$v = other as _$StudentDto;
  }

  @override
  void update(void Function(StudentDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StudentDto build() => _build();

  _$StudentDto _build() {
    final _$result =
        _$v ??
        _$StudentDto._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'StudentDto', 'id'),
          fullName: BuiltValueNullFieldError.checkNotNull(
            fullName,
            r'StudentDto',
            'fullName',
          ),
          gender: gender,
          status: BuiltValueNullFieldError.checkNotNull(
            status,
            r'StudentDto',
            'status',
          ),
          currentCircleId: currentCircleId,
          currentMosqueId: BuiltValueNullFieldError.checkNotNull(
            currentMosqueId,
            r'StudentDto',
            'currentMosqueId',
          ),
          createdAt: BuiltValueNullFieldError.checkNotNull(
            createdAt,
            r'StudentDto',
            'createdAt',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
