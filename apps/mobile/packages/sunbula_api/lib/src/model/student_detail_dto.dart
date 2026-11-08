//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:sunbula_api/src/model/student_detail_dto_guardians_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'student_detail_dto.g.dart';

/// StudentDetailDto
///
/// Properties:
/// * [id]
/// * [fullName]
/// * [gender]
/// * [status]
/// * [currentCircleId]
/// * [currentMosqueId]
/// * [createdAt]
/// * [view]
/// * [guardians]
@BuiltValue()
abstract class StudentDetailDto
    implements Built<StudentDetailDto, StudentDetailDtoBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'fullName')
  String get fullName;

  @BuiltValueField(wireName: r'gender')
  StudentDetailDtoGenderEnum? get gender;
  // enum genderEnum {  MALE,  FEMALE,  };

  @BuiltValueField(wireName: r'status')
  StudentDetailDtoStatusEnum get status;
  // enum statusEnum {  ACTIVE,  INACTIVE,  };

  @BuiltValueField(wireName: r'currentCircleId')
  String? get currentCircleId;

  @BuiltValueField(wireName: r'currentMosqueId')
  String get currentMosqueId;

  @BuiltValueField(wireName: r'createdAt')
  String get createdAt;

  @BuiltValueField(wireName: r'view')
  StudentDetailDtoViewEnum get view;
  // enum viewEnum {  current,  };

  @BuiltValueField(wireName: r'guardians')
  BuiltList<StudentDetailDtoGuardiansInner> get guardians;

  StudentDetailDto._();

  factory StudentDetailDto([void updates(StudentDetailDtoBuilder b)]) =
      _$StudentDetailDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StudentDetailDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StudentDetailDto> get serializer =>
      _$StudentDetailDtoSerializer();
}

class _$StudentDetailDtoSerializer
    implements PrimitiveSerializer<StudentDetailDto> {
  @override
  final Iterable<Type> types = const [StudentDetailDto, _$StudentDetailDto];

  @override
  final String wireName = r'StudentDetailDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StudentDetailDto object, {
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
            specifiedType: const FullType.nullable(StudentDetailDtoGenderEnum),
          );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(StudentDetailDtoStatusEnum),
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
    yield r'view';
    yield serializers.serialize(
      object.view,
      specifiedType: const FullType(StudentDetailDtoViewEnum),
    );
    yield r'guardians';
    yield serializers.serialize(
      object.guardians,
      specifiedType: const FullType(BuiltList, [
        FullType(StudentDetailDtoGuardiansInner),
      ]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StudentDetailDto object, {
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
    required StudentDetailDtoBuilder result,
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
                      StudentDetailDtoGenderEnum,
                    ),
                  )
                  as StudentDetailDtoGenderEnum?;
          if (valueDes == null) continue;
          result.gender = valueDes;
          break;
        case r'status':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(StudentDetailDtoStatusEnum),
                  )
                  as StudentDetailDtoStatusEnum;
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
        case r'view':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(StudentDetailDtoViewEnum),
                  )
                  as StudentDetailDtoViewEnum;
          result.view = valueDes;
          break;
        case r'guardians':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(StudentDetailDtoGuardiansInner),
                    ]),
                  )
                  as BuiltList<StudentDetailDtoGuardiansInner>;
          result.guardians.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StudentDetailDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StudentDetailDtoBuilder();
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

class StudentDetailDtoGenderEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'MALE')
  static const StudentDetailDtoGenderEnum MALE =
      _$studentDetailDtoGenderEnum_MALE;
  @BuiltValueEnumConst(wireName: r'FEMALE')
  static const StudentDetailDtoGenderEnum FEMALE =
      _$studentDetailDtoGenderEnum_FEMALE;

  static Serializer<StudentDetailDtoGenderEnum> get serializer =>
      _$studentDetailDtoGenderEnumSerializer;

  const StudentDetailDtoGenderEnum._(String name) : super(name);

  static BuiltSet<StudentDetailDtoGenderEnum> get values =>
      _$studentDetailDtoGenderEnumValues;
  static StudentDetailDtoGenderEnum valueOf(String name) =>
      _$studentDetailDtoGenderEnumValueOf(name);
}

class StudentDetailDtoStatusEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'ACTIVE')
  static const StudentDetailDtoStatusEnum ACTIVE =
      _$studentDetailDtoStatusEnum_ACTIVE;
  @BuiltValueEnumConst(wireName: r'INACTIVE')
  static const StudentDetailDtoStatusEnum INACTIVE =
      _$studentDetailDtoStatusEnum_INACTIVE;

  static Serializer<StudentDetailDtoStatusEnum> get serializer =>
      _$studentDetailDtoStatusEnumSerializer;

  const StudentDetailDtoStatusEnum._(String name) : super(name);

  static BuiltSet<StudentDetailDtoStatusEnum> get values =>
      _$studentDetailDtoStatusEnumValues;
  static StudentDetailDtoStatusEnum valueOf(String name) =>
      _$studentDetailDtoStatusEnumValueOf(name);
}

class StudentDetailDtoViewEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'current')
  static const StudentDetailDtoViewEnum current =
      _$studentDetailDtoViewEnum_current;

  static Serializer<StudentDetailDtoViewEnum> get serializer =>
      _$studentDetailDtoViewEnumSerializer;

  const StudentDetailDtoViewEnum._(String name) : super(name);

  static BuiltSet<StudentDetailDtoViewEnum> get values =>
      _$studentDetailDtoViewEnumValues;
  static StudentDetailDtoViewEnum valueOf(String name) =>
      _$studentDetailDtoViewEnumValueOf(name);
}
