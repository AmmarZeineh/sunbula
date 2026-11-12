//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sunbula_api/src/model/invite_withheld_dto.dart';
import 'package:sunbula_api/src/model/issued_invite_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/one_of.dart';

part 'circles_controller_invite_teacher201_response.g.dart';

/// CirclesControllerInviteTeacher201Response
///
/// Properties:
/// * [code]
/// * [expiresAt]
/// * [whatsappUrl]
/// * [message]
/// * [inviteWithheld]
@BuiltValue()
abstract class CirclesControllerInviteTeacher201Response
    implements
        Built<
          CirclesControllerInviteTeacher201Response,
          CirclesControllerInviteTeacher201ResponseBuilder
        > {
  /// One Of [InviteWithheldDto], [IssuedInviteDto]
  OneOf get oneOf;

  CirclesControllerInviteTeacher201Response._();

  factory CirclesControllerInviteTeacher201Response([
    void updates(CirclesControllerInviteTeacher201ResponseBuilder b),
  ]) = _$CirclesControllerInviteTeacher201Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CirclesControllerInviteTeacher201ResponseBuilder b) =>
      b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CirclesControllerInviteTeacher201Response> get serializer =>
      _$CirclesControllerInviteTeacher201ResponseSerializer();
}

class _$CirclesControllerInviteTeacher201ResponseSerializer
    implements PrimitiveSerializer<CirclesControllerInviteTeacher201Response> {
  @override
  final Iterable<Type> types = const [
    CirclesControllerInviteTeacher201Response,
    _$CirclesControllerInviteTeacher201Response,
  ];

  @override
  final String wireName = r'CirclesControllerInviteTeacher201Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CirclesControllerInviteTeacher201Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    CirclesControllerInviteTeacher201Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final oneOf = object.oneOf;
    return serializers.serialize(
      oneOf.value,
      specifiedType: FullType(oneOf.valueType),
    )!;
  }

  @override
  CirclesControllerInviteTeacher201Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CirclesControllerInviteTeacher201ResponseBuilder();
    Object? oneOfDataSrc;
    final targetType = const FullType(OneOf, [
      FullType(IssuedInviteDto),
      FullType(InviteWithheldDto),
    ]);
    oneOfDataSrc = serialized;
    result.oneOf =
        serializers.deserialize(oneOfDataSrc, specifiedType: targetType)
            as OneOf;
    return result.build();
  }
}
