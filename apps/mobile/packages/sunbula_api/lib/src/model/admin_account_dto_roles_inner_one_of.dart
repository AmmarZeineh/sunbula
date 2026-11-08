//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_account_dto_roles_inner_one_of.g.dart';

/// AdminAccountDtoRolesInnerOneOf
///
/// Properties:
/// * [role]
@BuiltValue()
abstract class AdminAccountDtoRolesInnerOneOf
    implements
        Built<
          AdminAccountDtoRolesInnerOneOf,
          AdminAccountDtoRolesInnerOneOfBuilder
        > {
  @BuiltValueField(wireName: r'role')
  AdminAccountDtoRolesInnerOneOfRoleEnum get role;
  // enum roleEnum {  ADMIN,  };

  AdminAccountDtoRolesInnerOneOf._();

  factory AdminAccountDtoRolesInnerOneOf([
    void updates(AdminAccountDtoRolesInnerOneOfBuilder b),
  ]) = _$AdminAccountDtoRolesInnerOneOf;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminAccountDtoRolesInnerOneOfBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminAccountDtoRolesInnerOneOf> get serializer =>
      _$AdminAccountDtoRolesInnerOneOfSerializer();
}

class _$AdminAccountDtoRolesInnerOneOfSerializer
    implements PrimitiveSerializer<AdminAccountDtoRolesInnerOneOf> {
  @override
  final Iterable<Type> types = const [
    AdminAccountDtoRolesInnerOneOf,
    _$AdminAccountDtoRolesInnerOneOf,
  ];

  @override
  final String wireName = r'AdminAccountDtoRolesInnerOneOf';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminAccountDtoRolesInnerOneOf object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(AdminAccountDtoRolesInnerOneOfRoleEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminAccountDtoRolesInnerOneOf object, {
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
    required AdminAccountDtoRolesInnerOneOfBuilder result,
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
                      AdminAccountDtoRolesInnerOneOfRoleEnum,
                    ),
                  )
                  as AdminAccountDtoRolesInnerOneOfRoleEnum;
          result.role = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminAccountDtoRolesInnerOneOf deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminAccountDtoRolesInnerOneOfBuilder();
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

class AdminAccountDtoRolesInnerOneOfRoleEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'ADMIN')
  static const AdminAccountDtoRolesInnerOneOfRoleEnum ADMIN =
      _$adminAccountDtoRolesInnerOneOfRoleEnum_ADMIN;

  static Serializer<AdminAccountDtoRolesInnerOneOfRoleEnum> get serializer =>
      _$adminAccountDtoRolesInnerOneOfRoleEnumSerializer;

  const AdminAccountDtoRolesInnerOneOfRoleEnum._(String name) : super(name);

  static BuiltSet<AdminAccountDtoRolesInnerOneOfRoleEnum> get values =>
      _$adminAccountDtoRolesInnerOneOfRoleEnumValues;
  static AdminAccountDtoRolesInnerOneOfRoleEnum valueOf(String name) =>
      _$adminAccountDtoRolesInnerOneOfRoleEnumValueOf(name);
}
