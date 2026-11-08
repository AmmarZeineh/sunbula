//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sunbula_api/src/model/issued_invite_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'add_guardian_response_dto.g.dart';

/// AddGuardianResponseDto
///
/// Properties:
/// * [invite]
/// * [inviteWithheld]
@BuiltValue()
abstract class AddGuardianResponseDto
    implements Built<AddGuardianResponseDto, AddGuardianResponseDtoBuilder> {
  @BuiltValueField(wireName: r'invite')
  IssuedInviteDto? get invite;

  @BuiltValueField(wireName: r'inviteWithheld')
  bool? get inviteWithheld;

  AddGuardianResponseDto._();

  factory AddGuardianResponseDto([
    void updates(AddGuardianResponseDtoBuilder b),
  ]) = _$AddGuardianResponseDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AddGuardianResponseDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AddGuardianResponseDto> get serializer =>
      _$AddGuardianResponseDtoSerializer();
}

class _$AddGuardianResponseDtoSerializer
    implements PrimitiveSerializer<AddGuardianResponseDto> {
  @override
  final Iterable<Type> types = const [
    AddGuardianResponseDto,
    _$AddGuardianResponseDto,
  ];

  @override
  final String wireName = r'AddGuardianResponseDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AddGuardianResponseDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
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
    AddGuardianResponseDto object, {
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
    required AddGuardianResponseDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
  AddGuardianResponseDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AddGuardianResponseDtoBuilder();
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
