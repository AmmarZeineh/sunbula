//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_mosque_student_dto.g.dart';

/// AdminMosqueStudentDto
///
/// Properties:
/// * [id]
/// * [fullName]
/// * [status]
@BuiltValue()
abstract class AdminMosqueStudentDto
    implements Built<AdminMosqueStudentDto, AdminMosqueStudentDtoBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'fullName')
  String get fullName;

  @BuiltValueField(wireName: r'status')
  AdminMosqueStudentDtoStatusEnum get status;
  // enum statusEnum {  ACTIVE,  INACTIVE,  };

  AdminMosqueStudentDto._();

  factory AdminMosqueStudentDto([
    void updates(AdminMosqueStudentDtoBuilder b),
  ]) = _$AdminMosqueStudentDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminMosqueStudentDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminMosqueStudentDto> get serializer =>
      _$AdminMosqueStudentDtoSerializer();
}

class _$AdminMosqueStudentDtoSerializer
    implements PrimitiveSerializer<AdminMosqueStudentDto> {
  @override
  final Iterable<Type> types = const [
    AdminMosqueStudentDto,
    _$AdminMosqueStudentDto,
  ];

  @override
  final String wireName = r'AdminMosqueStudentDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminMosqueStudentDto object, {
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
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(AdminMosqueStudentDtoStatusEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminMosqueStudentDto object, {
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
    required AdminMosqueStudentDtoBuilder result,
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
        case r'status':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(
                      AdminMosqueStudentDtoStatusEnum,
                    ),
                  )
                  as AdminMosqueStudentDtoStatusEnum;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminMosqueStudentDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminMosqueStudentDtoBuilder();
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

class AdminMosqueStudentDtoStatusEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'ACTIVE')
  static const AdminMosqueStudentDtoStatusEnum ACTIVE =
      _$adminMosqueStudentDtoStatusEnum_ACTIVE;
  @BuiltValueEnumConst(wireName: r'INACTIVE')
  static const AdminMosqueStudentDtoStatusEnum INACTIVE =
      _$adminMosqueStudentDtoStatusEnum_INACTIVE;

  static Serializer<AdminMosqueStudentDtoStatusEnum> get serializer =>
      _$adminMosqueStudentDtoStatusEnumSerializer;

  const AdminMosqueStudentDtoStatusEnum._(String name) : super(name);

  static BuiltSet<AdminMosqueStudentDtoStatusEnum> get values =>
      _$adminMosqueStudentDtoStatusEnumValues;
  static AdminMosqueStudentDtoStatusEnum valueOf(String name) =>
      _$adminMosqueStudentDtoStatusEnumValueOf(name);
}
