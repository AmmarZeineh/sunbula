//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sunbula_api/src/model/add_guardian_dto.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'create_student_dto.g.dart';

/// CreateStudentDto
///
/// Properties:
/// * [fullName]
/// * [gender]
/// * [guardians]
/// * [idempotencyKey]
@BuiltValue()
abstract class CreateStudentDto
    implements Built<CreateStudentDto, CreateStudentDtoBuilder> {
  @BuiltValueField(wireName: r'fullName')
  String get fullName;

  @BuiltValueField(wireName: r'gender')
  CreateStudentDtoGenderEnum get gender;
  // enum genderEnum {  MALE,  FEMALE,  };

  @BuiltValueField(wireName: r'guardians')
  BuiltList<AddGuardianDto> get guardians;

  @BuiltValueField(wireName: r'idempotencyKey')
  String? get idempotencyKey;

  CreateStudentDto._();

  factory CreateStudentDto([void updates(CreateStudentDtoBuilder b)]) =
      _$CreateStudentDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CreateStudentDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CreateStudentDto> get serializer =>
      _$CreateStudentDtoSerializer();
}

class _$CreateStudentDtoSerializer
    implements PrimitiveSerializer<CreateStudentDto> {
  @override
  final Iterable<Type> types = const [CreateStudentDto, _$CreateStudentDto];

  @override
  final String wireName = r'CreateStudentDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CreateStudentDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'fullName';
    yield serializers.serialize(
      object.fullName,
      specifiedType: const FullType(String),
    );
    yield r'gender';
    yield serializers.serialize(
      object.gender,
      specifiedType: const FullType(CreateStudentDtoGenderEnum),
    );
    yield r'guardians';
    yield serializers.serialize(
      object.guardians,
      specifiedType: const FullType(BuiltList, [FullType(AddGuardianDto)]),
    );
    if (object.idempotencyKey != null) {
      yield r'idempotencyKey';
      yield serializers.serialize(
        object.idempotencyKey,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CreateStudentDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(
      serializers,
      object,
      specifiedType: specifiedType,
    ).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CreateStudentDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'fullName':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.fullName = valueDes;
          break;
        case r'gender':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(CreateStudentDtoGenderEnum),
                  )
                  as CreateStudentDtoGenderEnum;
          result.gender = valueDes;
          break;
        case r'guardians':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(AddGuardianDto),
                    ]),
                  )
                  as BuiltList<AddGuardianDto>;
          result.guardians.replace(valueDes);
          break;
        case r'idempotencyKey':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.idempotencyKey = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CreateStudentDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CreateStudentDtoBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

class CreateStudentDtoGenderEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'MALE')
  static const CreateStudentDtoGenderEnum MALE =
      _$createStudentDtoGenderEnum_MALE;
  @BuiltValueEnumConst(wireName: r'FEMALE')
  static const CreateStudentDtoGenderEnum FEMALE =
      _$createStudentDtoGenderEnum_FEMALE;

  static Serializer<CreateStudentDtoGenderEnum> get serializer =>
      _$createStudentDtoGenderEnumSerializer;

  const CreateStudentDtoGenderEnum._(String name) : super(name);

  static BuiltSet<CreateStudentDtoGenderEnum> get values =>
      _$createStudentDtoGenderEnumValues;
  static CreateStudentDtoGenderEnum valueOf(String name) =>
      _$createStudentDtoGenderEnumValueOf(name);
}
