//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'invite_withheld_dto.g.dart';

/// InviteWithheldDto
///
/// Properties:
/// * [inviteWithheld]
@BuiltValue()
abstract class InviteWithheldDto
    implements Built<InviteWithheldDto, InviteWithheldDtoBuilder> {
  @BuiltValueField(wireName: r'inviteWithheld')
  bool get inviteWithheld;

  InviteWithheldDto._();

  factory InviteWithheldDto([void updates(InviteWithheldDtoBuilder b)]) =
      _$InviteWithheldDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InviteWithheldDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<InviteWithheldDto> get serializer =>
      _$InviteWithheldDtoSerializer();
}

class _$InviteWithheldDtoSerializer
    implements PrimitiveSerializer<InviteWithheldDto> {
  @override
  final Iterable<Type> types = const [InviteWithheldDto, _$InviteWithheldDto];

  @override
  final String wireName = r'InviteWithheldDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    InviteWithheldDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'inviteWithheld';
    yield serializers.serialize(
      object.inviteWithheld,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    InviteWithheldDto object, {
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
    required InviteWithheldDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'inviteWithheld':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(bool),
                  )
                  as bool;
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
  InviteWithheldDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InviteWithheldDtoBuilder();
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
