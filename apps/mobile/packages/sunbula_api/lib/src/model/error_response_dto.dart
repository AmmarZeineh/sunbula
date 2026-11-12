//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sunbula_api/src/model/error_response_dto_error.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'error_response_dto.g.dart';

/// ErrorResponseDto
///
/// Properties:
/// * [error]
@BuiltValue()
abstract class ErrorResponseDto
    implements Built<ErrorResponseDto, ErrorResponseDtoBuilder> {
  @BuiltValueField(wireName: r'error')
  ErrorResponseDtoError get error;

  ErrorResponseDto._();

  factory ErrorResponseDto([void updates(ErrorResponseDtoBuilder b)]) =
      _$ErrorResponseDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ErrorResponseDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ErrorResponseDto> get serializer =>
      _$ErrorResponseDtoSerializer();
}

class _$ErrorResponseDtoSerializer
    implements PrimitiveSerializer<ErrorResponseDto> {
  @override
  final Iterable<Type> types = const [ErrorResponseDto, _$ErrorResponseDto];

  @override
  final String wireName = r'ErrorResponseDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ErrorResponseDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'error';
    yield serializers.serialize(
      object.error,
      specifiedType: const FullType(ErrorResponseDtoError),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ErrorResponseDto object, {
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
    required ErrorResponseDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'error':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(ErrorResponseDtoError),
                  )
                  as ErrorResponseDtoError;
          result.error.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ErrorResponseDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ErrorResponseDtoBuilder();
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
