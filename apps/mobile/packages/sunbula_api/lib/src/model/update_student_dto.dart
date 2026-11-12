//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'update_student_dto.g.dart';

/// UpdateStudentDto
///
/// Properties:
/// * [fullName]
/// * [gender]
@BuiltValue()
abstract class UpdateStudentDto
    implements Built<UpdateStudentDto, UpdateStudentDtoBuilder> {
  @BuiltValueField(wireName: r'fullName')
  String? get fullName;

  @BuiltValueField(wireName: r'gender')
  UpdateStudentDtoGenderEnum? get gender;
  // enum genderEnum {  MALE,  FEMALE,  };

  UpdateStudentDto._();

  factory UpdateStudentDto([void updates(UpdateStudentDtoBuilder b)]) =
      _$UpdateStudentDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UpdateStudentDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UpdateStudentDto> get serializer =>
      _$UpdateStudentDtoSerializer();
}

class _$UpdateStudentDtoSerializer
    implements PrimitiveSerializer<UpdateStudentDto> {
  @override
  final Iterable<Type> types = const [UpdateStudentDto, _$UpdateStudentDto];

  @override
  final String wireName = r'UpdateStudentDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UpdateStudentDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.fullName != null) {
      yield r'fullName';
      yield serializers.serialize(
        object.fullName,
        specifiedType: const FullType(String),
      );
    }
    if (object.gender != null) {
      yield r'gender';
      yield serializers.serialize(
        object.gender,
        specifiedType: const FullType(UpdateStudentDtoGenderEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    UpdateStudentDto object, {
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
    required UpdateStudentDtoBuilder result,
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
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.fullName = valueDes;
          break;
        case r'gender':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(
                      UpdateStudentDtoGenderEnum,
                    ),
                  )
                  as UpdateStudentDtoGenderEnum?;
          if (valueDes == null) continue;
          result.gender = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UpdateStudentDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UpdateStudentDtoBuilder();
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

class UpdateStudentDtoGenderEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'MALE')
  static const UpdateStudentDtoGenderEnum MALE =
      _$updateStudentDtoGenderEnum_MALE;
  @BuiltValueEnumConst(wireName: r'FEMALE')
  static const UpdateStudentDtoGenderEnum FEMALE =
      _$updateStudentDtoGenderEnum_FEMALE;

  static Serializer<UpdateStudentDtoGenderEnum> get serializer =>
      _$updateStudentDtoGenderEnumSerializer;

  const UpdateStudentDtoGenderEnum._(String name) : super(name);

  static BuiltSet<UpdateStudentDtoGenderEnum> get values =>
      _$updateStudentDtoGenderEnumValues;
  static UpdateStudentDtoGenderEnum valueOf(String name) =>
      _$updateStudentDtoGenderEnumValueOf(name);
}
