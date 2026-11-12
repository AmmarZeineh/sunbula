// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_student_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CreateStudentDtoGenderEnum _$createStudentDtoGenderEnum_MALE =
    const CreateStudentDtoGenderEnum._('MALE');
const CreateStudentDtoGenderEnum _$createStudentDtoGenderEnum_FEMALE =
    const CreateStudentDtoGenderEnum._('FEMALE');

CreateStudentDtoGenderEnum _$createStudentDtoGenderEnumValueOf(String name) {
  switch (name) {
    case 'MALE':
      return _$createStudentDtoGenderEnum_MALE;
    case 'FEMALE':
      return _$createStudentDtoGenderEnum_FEMALE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CreateStudentDtoGenderEnum> _$createStudentDtoGenderEnumValues =
    BuiltSet<CreateStudentDtoGenderEnum>(const <CreateStudentDtoGenderEnum>[
      _$createStudentDtoGenderEnum_MALE,
      _$createStudentDtoGenderEnum_FEMALE,
    ]);

Serializer<CreateStudentDtoGenderEnum> _$createStudentDtoGenderEnumSerializer =
    _$CreateStudentDtoGenderEnumSerializer();

class _$CreateStudentDtoGenderEnumSerializer
    implements PrimitiveSerializer<CreateStudentDtoGenderEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'MALE': 'MALE',
    'FEMALE': 'FEMALE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'MALE': 'MALE',
    'FEMALE': 'FEMALE',
  };

  @override
  final Iterable<Type> types = const <Type>[CreateStudentDtoGenderEnum];
  @override
  final String wireName = 'CreateStudentDtoGenderEnum';

  @override
  Object serialize(
    Serializers serializers,
    CreateStudentDtoGenderEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  CreateStudentDtoGenderEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => CreateStudentDtoGenderEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$CreateStudentDto extends CreateStudentDto {
  @override
  final String fullName;
  @override
  final CreateStudentDtoGenderEnum gender;
  @override
  final BuiltList<AddGuardianDto> guardians;
  @override
  final String? idempotencyKey;

  factory _$CreateStudentDto([
    void Function(CreateStudentDtoBuilder)? updates,
  ]) => (CreateStudentDtoBuilder()..update(updates))._build();

  _$CreateStudentDto._({
    required this.fullName,
    required this.gender,
    required this.guardians,
    this.idempotencyKey,
  }) : super._();
  @override
  CreateStudentDto rebuild(void Function(CreateStudentDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CreateStudentDtoBuilder toBuilder() =>
      CreateStudentDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CreateStudentDto &&
        fullName == other.fullName &&
        gender == other.gender &&
        guardians == other.guardians &&
        idempotencyKey == other.idempotencyKey;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, fullName.hashCode);
    _$hash = $jc(_$hash, gender.hashCode);
    _$hash = $jc(_$hash, guardians.hashCode);
    _$hash = $jc(_$hash, idempotencyKey.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CreateStudentDto')
          ..add('fullName', fullName)
          ..add('gender', gender)
          ..add('guardians', guardians)
          ..add('idempotencyKey', idempotencyKey))
        .toString();
  }
}

class CreateStudentDtoBuilder
    implements Builder<CreateStudentDto, CreateStudentDtoBuilder> {
  _$CreateStudentDto? _$v;

  String? _fullName;
  String? get fullName => _$this._fullName;
  set fullName(String? fullName) => _$this._fullName = fullName;

  CreateStudentDtoGenderEnum? _gender;
  CreateStudentDtoGenderEnum? get gender => _$this._gender;
  set gender(CreateStudentDtoGenderEnum? gender) => _$this._gender = gender;

  ListBuilder<AddGuardianDto>? _guardians;
  ListBuilder<AddGuardianDto> get guardians =>
      _$this._guardians ??= ListBuilder<AddGuardianDto>();
  set guardians(ListBuilder<AddGuardianDto>? guardians) =>
      _$this._guardians = guardians;

  String? _idempotencyKey;
  String? get idempotencyKey => _$this._idempotencyKey;
  set idempotencyKey(String? idempotencyKey) =>
      _$this._idempotencyKey = idempotencyKey;

  CreateStudentDtoBuilder() {
    CreateStudentDto._defaults(this);
  }

  CreateStudentDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _fullName = $v.fullName;
      _gender = $v.gender;
      _guardians = $v.guardians.toBuilder();
      _idempotencyKey = $v.idempotencyKey;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CreateStudentDto other) {
    _$v = other as _$CreateStudentDto;
  }

  @override
  void update(void Function(CreateStudentDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CreateStudentDto build() => _build();

  _$CreateStudentDto _build() {
    _$CreateStudentDto _$result;
    try {
      _$result =
          _$v ??
          _$CreateStudentDto._(
            fullName: BuiltValueNullFieldError.checkNotNull(
              fullName,
              r'CreateStudentDto',
              'fullName',
            ),
            gender: BuiltValueNullFieldError.checkNotNull(
              gender,
              r'CreateStudentDto',
              'gender',
            ),
            guardians: guardians.build(),
            idempotencyKey: idempotencyKey,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'guardians';
        guardians.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'CreateStudentDto',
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
