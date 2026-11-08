//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_account_dto_roles_inner_one_of3.g.dart';

/// AdminAccountDtoRolesInnerOneOf3
///
/// Properties:
/// * [role]
/// * [studentId]
/// * [studentName]
/// * [mosqueName]
@BuiltValue()
abstract class AdminAccountDtoRolesInnerOneOf3
    implements
        Built<
          AdminAccountDtoRolesInnerOneOf3,
          AdminAccountDtoRolesInnerOneOf3Builder
        > {
  @BuiltValueField(wireName: r'role')
  AdminAccountDtoRolesInnerOneOf3RoleEnum get role;
  // enum roleEnum {  GUARDIAN,  };

  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  @BuiltValueField(wireName: r'studentName')
  String get studentName;

  @BuiltValueField(wireName: r'mosqueName')
  String? get mosqueName;

  AdminAccountDtoRolesInnerOneOf3._();

  factory AdminAccountDtoRolesInnerOneOf3([
    void updates(AdminAccountDtoRolesInnerOneOf3Builder b),
  ]) = _$AdminAccountDtoRolesInnerOneOf3;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminAccountDtoRolesInnerOneOf3Builder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminAccountDtoRolesInnerOneOf3> get serializer =>
      _$AdminAccountDtoRolesInnerOneOf3Serializer();
}

class _$AdminAccountDtoRolesInnerOneOf3Serializer
    implements PrimitiveSerializer<AdminAccountDtoRolesInnerOneOf3> {
  @override
  final Iterable<Type> types = const [
    AdminAccountDtoRolesInnerOneOf3,
    _$AdminAccountDtoRolesInnerOneOf3,
  ];

  @override
  final String wireName = r'AdminAccountDtoRolesInnerOneOf3';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminAccountDtoRolesInnerOneOf3 object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(AdminAccountDtoRolesInnerOneOf3RoleEnum),
    );
    yield r'studentId';
    yield serializers.serialize(
      object.studentId,
      specifiedType: const FullType(String),
    );
    yield r'studentName';
    yield serializers.serialize(
      object.studentName,
      specifiedType: const FullType(String),
    );
    yield r'mosqueName';
    yield object.mosqueName == null
        ? null
        : serializers.serialize(
            object.mosqueName,
            specifiedType: const FullType.nullable(String),
          );
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminAccountDtoRolesInnerOneOf3 object, {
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
    required AdminAccountDtoRolesInnerOneOf3Builder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'role':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(
                      AdminAccountDtoRolesInnerOneOf3RoleEnum,
                    ),
                  )
                  as AdminAccountDtoRolesInnerOneOf3RoleEnum;
          result.role = valueDes;
          break;
        case r'studentId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.studentId = valueDes;
          break;
        case r'studentName':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.studentName = valueDes;
          break;
        case r'mosqueName':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.mosqueName = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminAccountDtoRolesInnerOneOf3 deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminAccountDtoRolesInnerOneOf3Builder();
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

class AdminAccountDtoRolesInnerOneOf3RoleEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'GUARDIAN')
  static const AdminAccountDtoRolesInnerOneOf3RoleEnum GUARDIAN =
      _$adminAccountDtoRolesInnerOneOf3RoleEnum_GUARDIAN;

  static Serializer<AdminAccountDtoRolesInnerOneOf3RoleEnum> get serializer =>
      _$adminAccountDtoRolesInnerOneOf3RoleEnumSerializer;

  const AdminAccountDtoRolesInnerOneOf3RoleEnum._(String name) : super(name);

  static BuiltSet<AdminAccountDtoRolesInnerOneOf3RoleEnum> get values =>
      _$adminAccountDtoRolesInnerOneOf3RoleEnumValues;
  static AdminAccountDtoRolesInnerOneOf3RoleEnum valueOf(String name) =>
      _$adminAccountDtoRolesInnerOneOf3RoleEnumValueOf(name);
}
