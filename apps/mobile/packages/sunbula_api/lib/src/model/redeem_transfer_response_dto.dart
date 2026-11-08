//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sunbula_api/src/model/student_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'redeem_transfer_response_dto.g.dart';

/// RedeemTransferResponseDto
///
/// Properties:
/// * [student]
@BuiltValue()
abstract class RedeemTransferResponseDto
    implements
        Built<RedeemTransferResponseDto, RedeemTransferResponseDtoBuilder> {
  @BuiltValueField(wireName: r'student')
  StudentDto get student;

  RedeemTransferResponseDto._();

  factory RedeemTransferResponseDto([
    void updates(RedeemTransferResponseDtoBuilder b),
  ]) = _$RedeemTransferResponseDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RedeemTransferResponseDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RedeemTransferResponseDto> get serializer =>
      _$RedeemTransferResponseDtoSerializer();
}

class _$RedeemTransferResponseDtoSerializer
    implements PrimitiveSerializer<RedeemTransferResponseDto> {
  @override
  final Iterable<Type> types = const [
    RedeemTransferResponseDto,
    _$RedeemTransferResponseDto,
  ];

  @override
  final String wireName = r'RedeemTransferResponseDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RedeemTransferResponseDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'student';
    yield serializers.serialize(
      object.student,
      specifiedType: const FullType(StudentDto),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RedeemTransferResponseDto object, {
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
    required RedeemTransferResponseDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'student':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(StudentDto),
                  )
                  as StudentDto;
          result.student.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RedeemTransferResponseDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RedeemTransferResponseDtoBuilder();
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
