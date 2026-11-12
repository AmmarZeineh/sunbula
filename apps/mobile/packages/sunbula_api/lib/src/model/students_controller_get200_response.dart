//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sunbula_api/src/model/student_detail_dto.dart';
import 'package:built_collection/built_collection.dart';
import 'package:sunbula_api/src/model/student_history_view_dto.dart';
import 'package:sunbula_api/src/model/student_detail_dto_guardians_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/one_of.dart';

part 'students_controller_get200_response.g.dart';

/// StudentsControllerGet200Response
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
abstract class StudentsControllerGet200Response
    implements
        Built<
          StudentsControllerGet200Response,
          StudentsControllerGet200ResponseBuilder
        > {
  /// One Of [StudentDetailDto], [StudentHistoryViewDto]
  OneOf get oneOf;

  static const String discriminatorFieldName = r'view';

  static const Map<String, Type> discriminatorMapping = {
    r'current': StudentDetailDto,
    r'history': StudentHistoryViewDto,
  };

  StudentsControllerGet200Response._();

  factory StudentsControllerGet200Response([
    void updates(StudentsControllerGet200ResponseBuilder b),
  ]) = _$StudentsControllerGet200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StudentsControllerGet200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StudentsControllerGet200Response> get serializer =>
      _$StudentsControllerGet200ResponseSerializer();
}

extension StudentsControllerGet200ResponseDiscriminatorExt
    on StudentsControllerGet200Response {
  String? get discriminatorValue {
    if (this is StudentDetailDto) {
      return r'current';
    }
    if (this is StudentHistoryViewDto) {
      return r'history';
    }
    return null;
  }
}

extension StudentsControllerGet200ResponseBuilderDiscriminatorExt
    on StudentsControllerGet200ResponseBuilder {
  String? get discriminatorValue {
    if (this is StudentDetailDtoBuilder) {
      return r'current';
    }
    if (this is StudentHistoryViewDtoBuilder) {
      return r'history';
    }
    return null;
  }
}

class _$StudentsControllerGet200ResponseSerializer
    implements PrimitiveSerializer<StudentsControllerGet200Response> {
  @override
  final Iterable<Type> types = const [
    StudentsControllerGet200Response,
    _$StudentsControllerGet200Response,
  ];

  @override
  final String wireName = r'StudentsControllerGet200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StudentsControllerGet200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    StudentsControllerGet200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final oneOf = object.oneOf;
    return serializers.serialize(
      oneOf.value,
      specifiedType: FullType(oneOf.valueType),
    )!;
  }

  @override
  StudentsControllerGet200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StudentsControllerGet200ResponseBuilder();
    Object? oneOfDataSrc;
    final serializedList = (serialized as Iterable<Object?>).toList();
    final discIndex =
        serializedList.indexOf(
          StudentsControllerGet200Response.discriminatorFieldName,
        ) +
        1;
    final discValue =
        serializers.deserialize(
              serializedList[discIndex],
              specifiedType: FullType(String),
            )
            as String;
    oneOfDataSrc = serialized;
    final oneOfTypes = [StudentDetailDto, StudentHistoryViewDto];
    Object oneOfResult;
    Type oneOfType;
    switch (discValue) {
      case r'current':
        oneOfResult =
            serializers.deserialize(
                  oneOfDataSrc,
                  specifiedType: FullType(StudentDetailDto),
                )
                as StudentDetailDto;
        oneOfType = StudentDetailDto;
        break;
      case r'history':
        oneOfResult =
            serializers.deserialize(
                  oneOfDataSrc,
                  specifiedType: FullType(StudentHistoryViewDto),
                )
                as StudentHistoryViewDto;
        oneOfType = StudentHistoryViewDto;
        break;
      default:
        throw UnsupportedError(
          "Couldn't deserialize oneOf for the discriminator value: ${discValue}",
        );
    }
    result.oneOf = OneOfDynamic(
      typeIndex: oneOfTypes.indexOf(oneOfType),
      types: oneOfTypes,
      value: oneOfResult,
    );
    return result.build();
  }
}

class StudentsControllerGet200ResponseGenderEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'MALE')
  static const StudentsControllerGet200ResponseGenderEnum MALE =
      _$studentsControllerGet200ResponseGenderEnum_MALE;
  @BuiltValueEnumConst(wireName: r'FEMALE')
  static const StudentsControllerGet200ResponseGenderEnum FEMALE =
      _$studentsControllerGet200ResponseGenderEnum_FEMALE;

  static Serializer<StudentsControllerGet200ResponseGenderEnum>
  get serializer => _$studentsControllerGet200ResponseGenderEnumSerializer;

  const StudentsControllerGet200ResponseGenderEnum._(String name) : super(name);

  static BuiltSet<StudentsControllerGet200ResponseGenderEnum> get values =>
      _$studentsControllerGet200ResponseGenderEnumValues;
  static StudentsControllerGet200ResponseGenderEnum valueOf(String name) =>
      _$studentsControllerGet200ResponseGenderEnumValueOf(name);
}

class StudentsControllerGet200ResponseStatusEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'ACTIVE')
  static const StudentsControllerGet200ResponseStatusEnum ACTIVE =
      _$studentsControllerGet200ResponseStatusEnum_ACTIVE;
  @BuiltValueEnumConst(wireName: r'INACTIVE')
  static const StudentsControllerGet200ResponseStatusEnum INACTIVE =
      _$studentsControllerGet200ResponseStatusEnum_INACTIVE;

  static Serializer<StudentsControllerGet200ResponseStatusEnum>
  get serializer => _$studentsControllerGet200ResponseStatusEnumSerializer;

  const StudentsControllerGet200ResponseStatusEnum._(String name) : super(name);

  static BuiltSet<StudentsControllerGet200ResponseStatusEnum> get values =>
      _$studentsControllerGet200ResponseStatusEnumValues;
  static StudentsControllerGet200ResponseStatusEnum valueOf(String name) =>
      _$studentsControllerGet200ResponseStatusEnumValueOf(name);
}

class StudentsControllerGet200ResponseViewEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'history')
  static const StudentsControllerGet200ResponseViewEnum history =
      _$studentsControllerGet200ResponseViewEnum_history;

  static Serializer<StudentsControllerGet200ResponseViewEnum> get serializer =>
      _$studentsControllerGet200ResponseViewEnumSerializer;

  const StudentsControllerGet200ResponseViewEnum._(String name) : super(name);

  static BuiltSet<StudentsControllerGet200ResponseViewEnum> get values =>
      _$studentsControllerGet200ResponseViewEnumValues;
  static StudentsControllerGet200ResponseViewEnum valueOf(String name) =>
      _$studentsControllerGet200ResponseViewEnumValueOf(name);
}
