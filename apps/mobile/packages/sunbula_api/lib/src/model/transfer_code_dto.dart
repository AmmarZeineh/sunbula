//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'transfer_code_dto.g.dart';

/// TransferCodeDto
///
/// Properties:
/// * [code]
/// * [expiresAt]
@BuiltValue()
abstract class TransferCodeDto
    implements Built<TransferCodeDto, TransferCodeDtoBuilder> {
  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'expiresAt')
  String get expiresAt;

  TransferCodeDto._();

  factory TransferCodeDto([void updates(TransferCodeDtoBuilder b)]) =
      _$TransferCodeDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TransferCodeDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TransferCodeDto> get serializer =>
      _$TransferCodeDtoSerializer();
}

class _$TransferCodeDtoSerializer
    implements PrimitiveSerializer<TransferCodeDto> {
  @override
  final Iterable<Type> types = const [TransferCodeDto, _$TransferCodeDto];

  @override
  final String wireName = r'TransferCodeDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TransferCodeDto object, {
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
  }

  @override
  Object serialize(
    Serializers serializers,
    TransferCodeDto object, {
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
    required TransferCodeDtoBuilder result,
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TransferCodeDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TransferCodeDtoBuilder();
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
