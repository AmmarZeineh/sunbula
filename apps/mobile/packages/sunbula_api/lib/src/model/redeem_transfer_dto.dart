//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'redeem_transfer_dto.g.dart';

/// RedeemTransferDto
///
/// Properties:
/// * [code]
/// * [circleId]
@BuiltValue()
abstract class RedeemTransferDto
    implements Built<RedeemTransferDto, RedeemTransferDtoBuilder> {
  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'circleId')
  String get circleId;

  RedeemTransferDto._();

  factory RedeemTransferDto([void updates(RedeemTransferDtoBuilder b)]) =
      _$RedeemTransferDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RedeemTransferDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RedeemTransferDto> get serializer =>
      _$RedeemTransferDtoSerializer();
}

class _$RedeemTransferDtoSerializer
    implements PrimitiveSerializer<RedeemTransferDto> {
  @override
  final Iterable<Type> types = const [RedeemTransferDto, _$RedeemTransferDto];

  @override
  final String wireName = r'RedeemTransferDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RedeemTransferDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    yield r'circleId';
    yield serializers.serialize(
      object.circleId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RedeemTransferDto object, {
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
    required RedeemTransferDtoBuilder result,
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
        case r'circleId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.circleId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RedeemTransferDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RedeemTransferDtoBuilder();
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
