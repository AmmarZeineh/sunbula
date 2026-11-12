//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sunbula_api/src/model/issued_invite_dto.dart';
import 'package:sunbula_api/src/model/circle_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'circle_with_invite_dto.g.dart';

/// CircleWithInviteDto
///
/// Properties:
/// * [circle]
/// * [invite]
/// * [inviteWithheld]
@BuiltValue()
abstract class CircleWithInviteDto
    implements Built<CircleWithInviteDto, CircleWithInviteDtoBuilder> {
  @BuiltValueField(wireName: r'circle')
  CircleDto get circle;

  @BuiltValueField(wireName: r'invite')
  IssuedInviteDto? get invite;

  @BuiltValueField(wireName: r'inviteWithheld')
  bool? get inviteWithheld;

  CircleWithInviteDto._();

  factory CircleWithInviteDto([void updates(CircleWithInviteDtoBuilder b)]) =
      _$CircleWithInviteDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CircleWithInviteDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CircleWithInviteDto> get serializer =>
      _$CircleWithInviteDtoSerializer();
}

class _$CircleWithInviteDtoSerializer
    implements PrimitiveSerializer<CircleWithInviteDto> {
  @override
  final Iterable<Type> types = const [
    CircleWithInviteDto,
    _$CircleWithInviteDto,
  ];

  @override
  final String wireName = r'CircleWithInviteDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CircleWithInviteDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'circle';
    yield serializers.serialize(
      object.circle,
      specifiedType: const FullType(CircleDto),
    );
    if (object.invite != null) {
      yield r'invite';
      yield serializers.serialize(
        object.invite,
        specifiedType: const FullType(IssuedInviteDto),
      );
    }
    if (object.inviteWithheld != null) {
      yield r'inviteWithheld';
      yield serializers.serialize(
        object.inviteWithheld,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CircleWithInviteDto object, {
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
    required CircleWithInviteDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'circle':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(CircleDto),
                  )
                  as CircleDto;
          result.circle.replace(valueDes);
          break;
        case r'invite':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(IssuedInviteDto),
                  )
                  as IssuedInviteDto?;
          if (valueDes == null) continue;
          result.invite.replace(valueDes);
          break;
        case r'inviteWithheld':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(bool),
                  )
                  as bool?;
          if (valueDes == null) continue;
          result.inviteWithheld = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CircleWithInviteDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CircleWithInviteDtoBuilder();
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
