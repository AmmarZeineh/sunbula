//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'move_student_dto.g.dart';

/// MoveStudentDto
///
/// Properties:
/// * [circleId]
@BuiltValue()
abstract class MoveStudentDto
    implements Built<MoveStudentDto, MoveStudentDtoBuilder> {
  @BuiltValueField(wireName: r'circleId')
  String get circleId;

  MoveStudentDto._();

  factory MoveStudentDto([void updates(MoveStudentDtoBuilder b)]) =
      _$MoveStudentDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MoveStudentDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MoveStudentDto> get serializer =>
      _$MoveStudentDtoSerializer();
}

class _$MoveStudentDtoSerializer
    implements PrimitiveSerializer<MoveStudentDto> {
  @override
  final Iterable<Type> types = const [MoveStudentDto, _$MoveStudentDto];

  @override
  final String wireName = r'MoveStudentDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MoveStudentDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'circleId';
    yield serializers.serialize(
      object.circleId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MoveStudentDto object, {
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
    required MoveStudentDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
  MoveStudentDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MoveStudentDtoBuilder();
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
