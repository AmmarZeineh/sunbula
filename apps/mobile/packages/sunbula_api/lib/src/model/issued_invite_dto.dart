//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'issued_invite_dto.g.dart';

/// IssuedInviteDto
///
/// Properties:
/// * [code]
/// * [expiresAt]
/// * [whatsappUrl]
/// * [message]
@BuiltValue()
abstract class IssuedInviteDto
    implements Built<IssuedInviteDto, IssuedInviteDtoBuilder> {
  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'expiresAt')
  String get expiresAt;

  @BuiltValueField(wireName: r'whatsappUrl')
  String get whatsappUrl;

  @BuiltValueField(wireName: r'message')
  String get message;

  IssuedInviteDto._();

  factory IssuedInviteDto([void updates(IssuedInviteDtoBuilder b)]) =
      _$IssuedInviteDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(IssuedInviteDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<IssuedInviteDto> get serializer =>
      _$IssuedInviteDtoSerializer();
}

class _$IssuedInviteDtoSerializer
    implements PrimitiveSerializer<IssuedInviteDto> {
  @override
  final Iterable<Type> types = const [IssuedInviteDto, _$IssuedInviteDto];

  @override
  final String wireName = r'IssuedInviteDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    IssuedInviteDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    yield r'expiresAt';
    yield serializers.serialize(
      object.expiresAt,
      specifiedType: const FullType(String),
    );
    yield r'whatsappUrl';
    yield serializers.serialize(
      object.whatsappUrl,
      specifiedType: const FullType(String),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    IssuedInviteDto object, {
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
    required IssuedInviteDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.code = valueDes;
          break;
        case r'expiresAt':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.expiresAt = valueDes;
          break;
        case r'whatsappUrl':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.whatsappUrl = valueDes;
          break;
        case r'message':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.message = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  IssuedInviteDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = IssuedInviteDtoBuilder();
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
