//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sunbula_api/src/model/mosque_dto.dart';
import 'package:sunbula_api/src/model/issued_invite_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mosque_with_invite_dto.g.dart';

/// MosqueWithInviteDto
///
/// Properties:
/// * [mosque]
/// * [invite]
@BuiltValue()
abstract class MosqueWithInviteDto
    implements Built<MosqueWithInviteDto, MosqueWithInviteDtoBuilder> {
  @BuiltValueField(wireName: r'mosque')
  MosqueDto get mosque;

  @BuiltValueField(wireName: r'invite')
  IssuedInviteDto? get invite;

  MosqueWithInviteDto._();

  factory MosqueWithInviteDto([void updates(MosqueWithInviteDtoBuilder b)]) =
      _$MosqueWithInviteDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MosqueWithInviteDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MosqueWithInviteDto> get serializer =>
      _$MosqueWithInviteDtoSerializer();
}

class _$MosqueWithInviteDtoSerializer
    implements PrimitiveSerializer<MosqueWithInviteDto> {
  @override
  final Iterable<Type> types = const [
    MosqueWithInviteDto,
    _$MosqueWithInviteDto,
  ];

  @override
  final String wireName = r'MosqueWithInviteDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MosqueWithInviteDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'mosque';
    yield serializers.serialize(
      object.mosque,
      specifiedType: const FullType(MosqueDto),
    );
    if (object.invite != null) {
      yield r'invite';
      yield serializers.serialize(
        object.invite,
        specifiedType: const FullType(IssuedInviteDto),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    MosqueWithInviteDto object, {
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
    required MosqueWithInviteDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'mosque':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(MosqueDto),
                  )
                  as MosqueDto;
          result.mosque.replace(valueDes);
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MosqueWithInviteDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MosqueWithInviteDtoBuilder();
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
