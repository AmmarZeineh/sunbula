//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sunbula_api/src/model/admin_account_dto_roles_inner_one_of2.dart';
import 'package:sunbula_api/src/model/admin_account_dto_roles_inner_one_of.dart';
import 'package:built_collection/built_collection.dart';
import 'package:sunbula_api/src/model/admin_account_dto_roles_inner_one_of1.dart';
import 'package:sunbula_api/src/model/admin_account_dto_roles_inner_one_of3.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/one_of.dart';

part 'admin_account_dto_roles_inner.g.dart';

/// AdminAccountDtoRolesInner
///
/// Properties:
/// * [role]
/// * [mosqueId]
/// * [mosqueName]
/// * [activeCircleCount]
/// * [activeStudentCount]
/// * [circleId]
/// * [circleName]
/// * [scheduleDays]
/// * [studentId]
/// * [studentName]
@BuiltValue()
abstract class AdminAccountDtoRolesInner
    implements
        Built<AdminAccountDtoRolesInner, AdminAccountDtoRolesInnerBuilder> {
  /// One Of [AdminAccountDtoRolesInnerOneOf], [AdminAccountDtoRolesInnerOneOf1], [AdminAccountDtoRolesInnerOneOf2], [AdminAccountDtoRolesInnerOneOf3]
  OneOf get oneOf;

  AdminAccountDtoRolesInner._();

  factory AdminAccountDtoRolesInner([
    void updates(AdminAccountDtoRolesInnerBuilder b),
  ]) = _$AdminAccountDtoRolesInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminAccountDtoRolesInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminAccountDtoRolesInner> get serializer =>
      _$AdminAccountDtoRolesInnerSerializer();
}

class _$AdminAccountDtoRolesInnerSerializer
    implements PrimitiveSerializer<AdminAccountDtoRolesInner> {
  @override
  final Iterable<Type> types = const [
    AdminAccountDtoRolesInner,
    _$AdminAccountDtoRolesInner,
  ];

  @override
  final String wireName = r'AdminAccountDtoRolesInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminAccountDtoRolesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    AdminAccountDtoRolesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final oneOf = object.oneOf;
    return serializers.serialize(
      oneOf.value,
      specifiedType: FullType(oneOf.valueType),
    )!;
  }

  @override
  AdminAccountDtoRolesInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminAccountDtoRolesInnerBuilder();
    Object? oneOfDataSrc;
    final targetType = const FullType(OneOf, [
      FullType(AdminAccountDtoRolesInnerOneOf),
      FullType(AdminAccountDtoRolesInnerOneOf1),
      FullType(AdminAccountDtoRolesInnerOneOf2),
      FullType(AdminAccountDtoRolesInnerOneOf3),
    ]);
    oneOfDataSrc = serialized;
    result.oneOf =
        serializers.deserialize(oneOfDataSrc, specifiedType: targetType)
            as OneOf;
    return result.build();
  }
}

class AdminAccountDtoRolesInnerRoleEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'GUARDIAN')
  static const AdminAccountDtoRolesInnerRoleEnum GUARDIAN =
      _$adminAccountDtoRolesInnerRoleEnum_GUARDIAN;

  static Serializer<AdminAccountDtoRolesInnerRoleEnum> get serializer =>
      _$adminAccountDtoRolesInnerRoleEnumSerializer;

  const AdminAccountDtoRolesInnerRoleEnum._(String name) : super(name);

  static BuiltSet<AdminAccountDtoRolesInnerRoleEnum> get values =>
      _$adminAccountDtoRolesInnerRoleEnumValues;
  static AdminAccountDtoRolesInnerRoleEnum valueOf(String name) =>
      _$adminAccountDtoRolesInnerRoleEnumValueOf(name);
}
