//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_account_dto_roles_inner_one_of2.g.dart';

/// AdminAccountDtoRolesInnerOneOf2
///
/// Properties:
/// * [role]
/// * [circleId]
/// * [circleName]
/// * [mosqueId]
/// * [mosqueName]
/// * [scheduleDays]
@BuiltValue()
abstract class AdminAccountDtoRolesInnerOneOf2
    implements
        Built<
          AdminAccountDtoRolesInnerOneOf2,
          AdminAccountDtoRolesInnerOneOf2Builder
        > {
  @BuiltValueField(wireName: r'role')
  AdminAccountDtoRolesInnerOneOf2RoleEnum get role;
  // enum roleEnum {  TEACHER,  };

  @BuiltValueField(wireName: r'circleId')
  String get circleId;

  @BuiltValueField(wireName: r'circleName')
  String get circleName;

  @BuiltValueField(wireName: r'mosqueId')
  String get mosqueId;

  @BuiltValueField(wireName: r'mosqueName')
  String get mosqueName;

  @BuiltValueField(wireName: r'scheduleDays')
  BuiltList<int> get scheduleDays;

  AdminAccountDtoRolesInnerOneOf2._();

  factory AdminAccountDtoRolesInnerOneOf2([
    void updates(AdminAccountDtoRolesInnerOneOf2Builder b),
  ]) = _$AdminAccountDtoRolesInnerOneOf2;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminAccountDtoRolesInnerOneOf2Builder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminAccountDtoRolesInnerOneOf2> get serializer =>
      _$AdminAccountDtoRolesInnerOneOf2Serializer();
}

class _$AdminAccountDtoRolesInnerOneOf2Serializer
    implements PrimitiveSerializer<AdminAccountDtoRolesInnerOneOf2> {
  @override
  final Iterable<Type> types = const [
    AdminAccountDtoRolesInnerOneOf2,
    _$AdminAccountDtoRolesInnerOneOf2,
  ];

  @override
  final String wireName = r'AdminAccountDtoRolesInnerOneOf2';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminAccountDtoRolesInnerOneOf2 object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(AdminAccountDtoRolesInnerOneOf2RoleEnum),
    );
    yield r'circleId';
    yield serializers.serialize(
      object.circleId,
      specifiedType: const FullType(String),
    );
    yield r'circleName';
    yield serializers.serialize(
      object.circleName,
      specifiedType: const FullType(String),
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
    yield r'scheduleDays';
    yield serializers.serialize(
      object.scheduleDays,
      specifiedType: const FullType(BuiltList, [FullType(int)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminAccountDtoRolesInnerOneOf2 object, {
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
    required AdminAccountDtoRolesInnerOneOf2Builder result,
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
                      AdminAccountDtoRolesInnerOneOf2RoleEnum,
                    ),
                  )
                  as AdminAccountDtoRolesInnerOneOf2RoleEnum;
          result.role = valueDes;
          break;
        case r'circleId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.circleId = valueDes;
          break;
        case r'circleName':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.circleName = valueDes;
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
        case r'scheduleDays':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [FullType(int)]),
                  )
                  as BuiltList<int>;
          result.scheduleDays.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminAccountDtoRolesInnerOneOf2 deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminAccountDtoRolesInnerOneOf2Builder();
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

class AdminAccountDtoRolesInnerOneOf2RoleEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'TEACHER')
  static const AdminAccountDtoRolesInnerOneOf2RoleEnum TEACHER =
      _$adminAccountDtoRolesInnerOneOf2RoleEnum_TEACHER;

  static Serializer<AdminAccountDtoRolesInnerOneOf2RoleEnum> get serializer =>
      _$adminAccountDtoRolesInnerOneOf2RoleEnumSerializer;

  const AdminAccountDtoRolesInnerOneOf2RoleEnum._(String name) : super(name);

  static BuiltSet<AdminAccountDtoRolesInnerOneOf2RoleEnum> get values =>
      _$adminAccountDtoRolesInnerOneOf2RoleEnumValues;
  static AdminAccountDtoRolesInnerOneOf2RoleEnum valueOf(String name) =>
      _$adminAccountDtoRolesInnerOneOf2RoleEnumValueOf(name);
}
