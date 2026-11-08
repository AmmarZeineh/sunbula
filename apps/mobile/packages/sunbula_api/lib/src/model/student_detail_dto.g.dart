// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_detail_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const StudentDetailDtoGenderEnum _$studentDetailDtoGenderEnum_MALE =
    const StudentDetailDtoGenderEnum._('MALE');
const StudentDetailDtoGenderEnum _$studentDetailDtoGenderEnum_FEMALE =
    const StudentDetailDtoGenderEnum._('FEMALE');

StudentDetailDtoGenderEnum _$studentDetailDtoGenderEnumValueOf(String name) {
  switch (name) {
    case 'MALE':
      return _$studentDetailDtoGenderEnum_MALE;
    case 'FEMALE':
      return _$studentDetailDtoGenderEnum_FEMALE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentDetailDtoGenderEnum> _$studentDetailDtoGenderEnumValues =
    BuiltSet<StudentDetailDtoGenderEnum>(const <StudentDetailDtoGenderEnum>[
      _$studentDetailDtoGenderEnum_MALE,
      _$studentDetailDtoGenderEnum_FEMALE,
    ]);

const StudentDetailDtoStatusEnum _$studentDetailDtoStatusEnum_ACTIVE =
    const StudentDetailDtoStatusEnum._('ACTIVE');
const StudentDetailDtoStatusEnum _$studentDetailDtoStatusEnum_INACTIVE =
    const StudentDetailDtoStatusEnum._('INACTIVE');

StudentDetailDtoStatusEnum _$studentDetailDtoStatusEnumValueOf(String name) {
  switch (name) {
    case 'ACTIVE':
      return _$studentDetailDtoStatusEnum_ACTIVE;
    case 'INACTIVE':
      return _$studentDetailDtoStatusEnum_INACTIVE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentDetailDtoStatusEnum> _$studentDetailDtoStatusEnumValues =
    BuiltSet<StudentDetailDtoStatusEnum>(const <StudentDetailDtoStatusEnum>[
      _$studentDetailDtoStatusEnum_ACTIVE,
      _$studentDetailDtoStatusEnum_INACTIVE,
    ]);

const StudentDetailDtoViewEnum _$studentDetailDtoViewEnum_current =
    const StudentDetailDtoViewEnum._('current');

StudentDetailDtoViewEnum _$studentDetailDtoViewEnumValueOf(String name) {
  switch (name) {
    case 'current':
      return _$studentDetailDtoViewEnum_current;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentDetailDtoViewEnum> _$studentDetailDtoViewEnumValues =
    BuiltSet<StudentDetailDtoViewEnum>(const <StudentDetailDtoViewEnum>[
      _$studentDetailDtoViewEnum_current,
    ]);

Serializer<StudentDetailDtoGenderEnum> _$studentDetailDtoGenderEnumSerializer =
    _$StudentDetailDtoGenderEnumSerializer();
Serializer<StudentDetailDtoStatusEnum> _$studentDetailDtoStatusEnumSerializer =
    _$StudentDetailDtoStatusEnumSerializer();
Serializer<StudentDetailDtoViewEnum> _$studentDetailDtoViewEnumSerializer =
    _$StudentDetailDtoViewEnumSerializer();

class _$StudentDetailDtoGenderEnumSerializer
    implements PrimitiveSerializer<StudentDetailDtoGenderEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'MALE': 'MALE',
    'FEMALE': 'FEMALE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'MALE': 'MALE',
    'FEMALE': 'FEMALE',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentDetailDtoGenderEnum];
  @override
  final String wireName = 'StudentDetailDtoGenderEnum';

  @override
  Object serialize(
    Serializers serializers,
    StudentDetailDtoGenderEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  StudentDetailDtoGenderEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => StudentDetailDtoGenderEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$StudentDetailDtoStatusEnumSerializer
    implements PrimitiveSerializer<StudentDetailDtoStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ACTIVE': 'ACTIVE',
    'INACTIVE': 'INACTIVE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ACTIVE': 'ACTIVE',
    'INACTIVE': 'INACTIVE',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentDetailDtoStatusEnum];
  @override
  final String wireName = 'StudentDetailDtoStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    StudentDetailDtoStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  StudentDetailDtoStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => StudentDetailDtoStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$StudentDetailDtoViewEnumSerializer
    implements PrimitiveSerializer<StudentDetailDtoViewEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'current': 'current',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'current': 'current',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentDetailDtoViewEnum];
  @override
  final String wireName = 'StudentDetailDtoViewEnum';

  @override
  Object serialize(
    Serializers serializers,
    StudentDetailDtoViewEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  StudentDetailDtoViewEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => StudentDetailDtoViewEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$StudentDetailDto extends StudentDetailDto {
  @override
  final String id;
  @override
  final String fullName;
  @override
  final StudentDetailDtoGenderEnum? gender;
  @override
  final StudentDetailDtoStatusEnum status;
  @override
  final String? currentCircleId;
  @override
  final String currentMosqueId;
  @override
  final String createdAt;
  @override
  final StudentDetailDtoViewEnum view;
  @override
  final BuiltList<StudentDetailDtoGuardiansInner> guardians;

  factory _$StudentDetailDto([
    void Function(StudentDetailDtoBuilder)? updates,
  ]) => (StudentDetailDtoBuilder()..update(updates))._build();

  _$StudentDetailDto._({
    required this.id,
    required this.fullName,
    this.gender,
    required this.status,
    this.currentCircleId,
    required this.currentMosqueId,
    required this.createdAt,
    required this.view,
    required this.guardians,
  }) : super._();
  @override
  StudentDetailDto rebuild(void Function(StudentDetailDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StudentDetailDtoBuilder toBuilder() =>
      StudentDetailDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StudentDetailDto &&
        id == other.id &&
        fullName == other.fullName &&
        gender == other.gender &&
        status == other.status &&
        currentCircleId == other.currentCircleId &&
        currentMosqueId == other.currentMosqueId &&
        createdAt == other.createdAt &&
        view == other.view &&
        guardians == other.guardians;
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
    _$hash = $jc(_$hash, view.hashCode);
    _$hash = $jc(_$hash, guardians.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StudentDetailDto')
          ..add('id', id)
          ..add('fullName', fullName)
          ..add('gender', gender)
          ..add('status', status)
          ..add('currentCircleId', currentCircleId)
          ..add('currentMosqueId', currentMosqueId)
          ..add('createdAt', createdAt)
          ..add('view', view)
          ..add('guardians', guardians))
        .toString();
  }
}

class StudentDetailDtoBuilder
    implements Builder<StudentDetailDto, StudentDetailDtoBuilder> {
  _$StudentDetailDto? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _fullName;
  String? get fullName => _$this._fullName;
  set fullName(String? fullName) => _$this._fullName = fullName;

  StudentDetailDtoGenderEnum? _gender;
  StudentDetailDtoGenderEnum? get gender => _$this._gender;
  set gender(StudentDetailDtoGenderEnum? gender) => _$this._gender = gender;

  StudentDetailDtoStatusEnum? _status;
  StudentDetailDtoStatusEnum? get status => _$this._status;
  set status(StudentDetailDtoStatusEnum? status) => _$this._status = status;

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

  StudentDetailDtoViewEnum? _view;
  StudentDetailDtoViewEnum? get view => _$this._view;
  set view(StudentDetailDtoViewEnum? view) => _$this._view = view;

  ListBuilder<StudentDetailDtoGuardiansInner>? _guardians;
  ListBuilder<StudentDetailDtoGuardiansInner> get guardians =>
      _$this._guardians ??= ListBuilder<StudentDetailDtoGuardiansInner>();
  set guardians(ListBuilder<StudentDetailDtoGuardiansInner>? guardians) =>
      _$this._guardians = guardians;

  StudentDetailDtoBuilder() {
    StudentDetailDto._defaults(this);
  }

  StudentDetailDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _fullName = $v.fullName;
      _gender = $v.gender;
      _status = $v.status;
      _currentCircleId = $v.currentCircleId;
      _currentMosqueId = $v.currentMosqueId;
      _createdAt = $v.createdAt;
      _view = $v.view;
      _guardians = $v.guardians.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StudentDetailDto other) {
    _$v = other as _$StudentDetailDto;
  }

  @override
  void update(void Function(StudentDetailDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StudentDetailDto build() => _build();

  _$StudentDetailDto _build() {
    _$StudentDetailDto _$result;
    try {
      _$result =
          _$v ??
          _$StudentDetailDto._(
            id: BuiltValueNullFieldError.checkNotNull(
              id,
              r'StudentDetailDto',
              'id',
            ),
            fullName: BuiltValueNullFieldError.checkNotNull(
              fullName,
              r'StudentDetailDto',
              'fullName',
            ),
            gender: gender,
            status: BuiltValueNullFieldError.checkNotNull(
              status,
              r'StudentDetailDto',
              'status',
            ),
            currentCircleId: currentCircleId,
            currentMosqueId: BuiltValueNullFieldError.checkNotNull(
              currentMosqueId,
              r'StudentDetailDto',
              'currentMosqueId',
            ),
            createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt,
              r'StudentDetailDto',
              'createdAt',
            ),
            view: BuiltValueNullFieldError.checkNotNull(
              view,
              r'StudentDetailDto',
              'view',
            ),
            guardians: guardians.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'guardians';
        guardians.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'StudentDetailDto',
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
