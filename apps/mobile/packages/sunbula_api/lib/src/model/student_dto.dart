//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'student_dto.g.dart';

/// StudentDto
///
/// Properties:
/// * [id]
/// * [fullName]
/// * [gender]
/// * [status]
/// * [currentCircleId]
/// * [currentMosqueId]
/// * [createdAt]
@BuiltValue()
abstract class StudentDto implements Built<StudentDto, StudentDtoBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'fullName')
  String get fullName;

  @BuiltValueField(wireName: r'gender')
  StudentDtoGenderEnum? get gender;
  // enum genderEnum {  MALE,  FEMALE,  };

  @BuiltValueField(wireName: r'status')
  StudentDtoStatusEnum get status;
  // enum statusEnum {  ACTIVE,  INACTIVE,  };

  @BuiltValueField(wireName: r'currentCircleId')
  String? get currentCircleId;

  @BuiltValueField(wireName: r'currentMosqueId')
  String get currentMosqueId;

  @BuiltValueField(wireName: r'createdAt')
  String get createdAt;

  StudentDto._();

  factory StudentDto([void updates(StudentDtoBuilder b)]) = _$StudentDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StudentDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StudentDto> get serializer => _$StudentDtoSerializer();
}

class _$StudentDtoSerializer implements PrimitiveSerializer<StudentDto> {
  @override
  final Iterable<Type> types = const [StudentDto, _$StudentDto];

  @override
  final String wireName = r'StudentDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StudentDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'fullName';
    yield serializers.serialize(
      object.fullName,
      specifiedType: const FullType(String),
    );
    yield r'gender';
    yield object.gender == null
        ? null
        : serializers.serialize(
            object.gender,
            specifiedType: const FullType.nullable(StudentDtoGenderEnum),
          );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(StudentDtoStatusEnum),
    );
    yield r'currentCircleId';
    yield object.currentCircleId == null
        ? null
        : serializers.serialize(
            object.currentCircleId,
            specifiedType: const FullType.nullable(String),
          );
    yield r'currentMosqueId';
    yield serializers.serialize(
      object.currentMosqueId,
      specifiedType: const FullType(String),
    );
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StudentDto object, {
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
    required StudentDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.id = valueDes;
          break;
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
                    specifiedType: const FullType.nullable(
                      StudentDtoGenderEnum,
                    ),
                  )
                  as StudentDtoGenderEnum?;
          if (valueDes == null) continue;
          result.gender = valueDes;
          break;
        case r'status':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(StudentDtoStatusEnum),
                  )
                  as StudentDtoStatusEnum;
          result.status = valueDes;
          break;
        case r'currentCircleId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.currentCircleId = valueDes;
          break;
        case r'currentMosqueId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.currentMosqueId = valueDes;
          break;
        case r'createdAt':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.createdAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StudentDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StudentDtoBuilder();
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

class StudentDtoGenderEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'MALE')
  static const StudentDtoGenderEnum MALE = _$studentDtoGenderEnum_MALE;
  @BuiltValueEnumConst(wireName: r'FEMALE')
  static const StudentDtoGenderEnum FEMALE = _$studentDtoGenderEnum_FEMALE;

  static Serializer<StudentDtoGenderEnum> get serializer =>
      _$studentDtoGenderEnumSerializer;

  const StudentDtoGenderEnum._(String name) : super(name);

  static BuiltSet<StudentDtoGenderEnum> get values =>
      _$studentDtoGenderEnumValues;
  static StudentDtoGenderEnum valueOf(String name) =>
      _$studentDtoGenderEnumValueOf(name);
}

class StudentDtoStatusEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'ACTIVE')
  static const StudentDtoStatusEnum ACTIVE = _$studentDtoStatusEnum_ACTIVE;
  @BuiltValueEnumConst(wireName: r'INACTIVE')
  static const StudentDtoStatusEnum INACTIVE = _$studentDtoStatusEnum_INACTIVE;

  static Serializer<StudentDtoStatusEnum> get serializer =>
      _$studentDtoStatusEnumSerializer;

  const StudentDtoStatusEnum._(String name) : super(name);

  static BuiltSet<StudentDtoStatusEnum> get values =>
      _$studentDtoStatusEnumValues;
  static StudentDtoStatusEnum valueOf(String name) =>
      _$studentDtoStatusEnumValueOf(name);
}
