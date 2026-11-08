// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_student_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const UpdateStudentDtoGenderEnum _$updateStudentDtoGenderEnum_MALE =
    const UpdateStudentDtoGenderEnum._('MALE');
const UpdateStudentDtoGenderEnum _$updateStudentDtoGenderEnum_FEMALE =
    const UpdateStudentDtoGenderEnum._('FEMALE');

UpdateStudentDtoGenderEnum _$updateStudentDtoGenderEnumValueOf(String name) {
  switch (name) {
    case 'MALE':
      return _$updateStudentDtoGenderEnum_MALE;
    case 'FEMALE':
      return _$updateStudentDtoGenderEnum_FEMALE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<UpdateStudentDtoGenderEnum> _$updateStudentDtoGenderEnumValues =
    BuiltSet<UpdateStudentDtoGenderEnum>(const <UpdateStudentDtoGenderEnum>[
      _$updateStudentDtoGenderEnum_MALE,
      _$updateStudentDtoGenderEnum_FEMALE,
    ]);

Serializer<UpdateStudentDtoGenderEnum> _$updateStudentDtoGenderEnumSerializer =
    _$UpdateStudentDtoGenderEnumSerializer();

class _$UpdateStudentDtoGenderEnumSerializer
    implements PrimitiveSerializer<UpdateStudentDtoGenderEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'MALE': 'MALE',
    'FEMALE': 'FEMALE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'MALE': 'MALE',
    'FEMALE': 'FEMALE',
  };

  @override
  final Iterable<Type> types = const <Type>[UpdateStudentDtoGenderEnum];
  @override
  final String wireName = 'UpdateStudentDtoGenderEnum';

  @override
  Object serialize(
    Serializers serializers,
    UpdateStudentDtoGenderEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  UpdateStudentDtoGenderEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => UpdateStudentDtoGenderEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$UpdateStudentDto extends UpdateStudentDto {
  @override
  final String? fullName;
  @override
  final UpdateStudentDtoGenderEnum? gender;

  factory _$UpdateStudentDto([
    void Function(UpdateStudentDtoBuilder)? updates,
  ]) => (UpdateStudentDtoBuilder()..update(updates))._build();

  _$UpdateStudentDto._({this.fullName, this.gender}) : super._();
  @override
  UpdateStudentDto rebuild(void Function(UpdateStudentDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UpdateStudentDtoBuilder toBuilder() =>
      UpdateStudentDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UpdateStudentDto &&
        fullName == other.fullName &&
        gender == other.gender;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, fullName.hashCode);
    _$hash = $jc(_$hash, gender.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UpdateStudentDto')
          ..add('fullName', fullName)
          ..add('gender', gender))
        .toString();
  }
}

class UpdateStudentDtoBuilder
    implements Builder<UpdateStudentDto, UpdateStudentDtoBuilder> {
  _$UpdateStudentDto? _$v;

  String? _fullName;
  String? get fullName => _$this._fullName;
  set fullName(String? fullName) => _$this._fullName = fullName;

  UpdateStudentDtoGenderEnum? _gender;
  UpdateStudentDtoGenderEnum? get gender => _$this._gender;
  set gender(UpdateStudentDtoGenderEnum? gender) => _$this._gender = gender;

  UpdateStudentDtoBuilder() {
    UpdateStudentDto._defaults(this);
  }

  UpdateStudentDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _fullName = $v.fullName;
      _gender = $v.gender;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UpdateStudentDto other) {
    _$v = other as _$UpdateStudentDto;
  }

  @override
  void update(void Function(UpdateStudentDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UpdateStudentDto build() => _build();

  _$UpdateStudentDto _build() {
    final _$result =
        _$v ?? _$UpdateStudentDto._(fullName: fullName, gender: gender);
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
