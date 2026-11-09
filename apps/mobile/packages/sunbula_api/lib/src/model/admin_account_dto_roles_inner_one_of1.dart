//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_account_dto_roles_inner_one_of1.g.dart';

/// AdminAccountDtoRolesInnerOneOf1
///
/// Properties:
/// * [role]
/// * [mosqueId]
/// * [mosqueName]
/// * [activeCircleCount]
/// * [activeStudentCount]
@BuiltValue()
abstract class AdminAccountDtoRolesInnerOneOf1
    implements
        Built<
          AdminAccountDtoRolesInnerOneOf1,
          AdminAccountDtoRolesInnerOneOf1Builder
        > {
  @BuiltValueField(wireName: r'role')
  AdminAccountDtoRolesInnerOneOf1RoleEnum get role;
  // enum roleEnum {  MANAGER,  };

  @BuiltValueField(wireName: r'mosqueId')
  String get mosqueId;

  @BuiltValueField(wireName: r'mosqueName')
  String get mosqueName;

  @BuiltValueField(wireName: r'activeCircleCount')
  int get activeCircleCount;

  @BuiltValueField(wireName: r'activeStudentCount')
  int get activeStudentCount;

  AdminAccountDtoRolesInnerOneOf1._();

  factory AdminAccountDtoRolesInnerOneOf1([
    void updates(AdminAccountDtoRolesInnerOneOf1Builder b),
  ]) = _$AdminAccountDtoRolesInnerOneOf1;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminAccountDtoRolesInnerOneOf1Builder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminAccountDtoRolesInnerOneOf1> get serializer =>
      _$AdminAccountDtoRolesInnerOneOf1Serializer();
}

class _$AdminAccountDtoRolesInnerOneOf1Serializer
    implements PrimitiveSerializer<AdminAccountDtoRolesInnerOneOf1> {
  @override
  final Iterable<Type> types = const [
    AdminAccountDtoRolesInnerOneOf1,
    _$AdminAccountDtoRolesInnerOneOf1,
  ];

  @override
  final String wireName = r'AdminAccountDtoRolesInnerOneOf1';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminAccountDtoRolesInnerOneOf1 object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(AdminAccountDtoRolesInnerOneOf1RoleEnum),
    );
    yield r'mosqueId';
    yield serializers.serialize(
      object.mosqueId,
      specifiedType: const FullType(String),
    );
    yield r'mosqueName';
    yield serializers.serialize(
      object.mosqueName,
      specifiedType: const FullType(String),
    );
    yield r'activeCircleCount';
    yield serializers.serialize(
      object.activeCircleCount,
      specifiedType: const FullType(int),
    );
    yield r'activeStudentCount';
    yield serializers.serialize(
      object.activeStudentCount,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminAccountDtoRolesInnerOneOf1 object, {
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
    required AdminAccountDtoRolesInnerOneOf1Builder result,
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
                      AdminAccountDtoRolesInnerOneOf1RoleEnum,
                    ),
                  )
                  as AdminAccountDtoRolesInnerOneOf1RoleEnum;
          result.role = valueDes;
          break;
        case r'mosqueId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.mosqueId = valueDes;
          break;
        case r'mosqueName':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.mosqueName = valueDes;
          break;
        case r'activeCircleCount':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.activeCircleCount = valueDes;
          break;
        case r'activeStudentCount':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.activeStudentCount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminAccountDtoRolesInnerOneOf1 deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminAccountDtoRolesInnerOneOf1Builder();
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

class AdminAccountDtoRolesInnerOneOf1RoleEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'MANAGER')
  static const AdminAccountDtoRolesInnerOneOf1RoleEnum MANAGER =
      _$adminAccountDtoRolesInnerOneOf1RoleEnum_MANAGER;

  static Serializer<AdminAccountDtoRolesInnerOneOf1RoleEnum> get serializer =>
      _$adminAccountDtoRolesInnerOneOf1RoleEnumSerializer;

  const AdminAccountDtoRolesInnerOneOf1RoleEnum._(String name) : super(name);

  static BuiltSet<AdminAccountDtoRolesInnerOneOf1RoleEnum> get values =>
      _$adminAccountDtoRolesInnerOneOf1RoleEnumValues;
  static AdminAccountDtoRolesInnerOneOf1RoleEnum valueOf(String name) =>
      _$adminAccountDtoRolesInnerOneOf1RoleEnumValueOf(name);
}
