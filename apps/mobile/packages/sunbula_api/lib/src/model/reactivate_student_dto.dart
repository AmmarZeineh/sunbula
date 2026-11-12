//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reactivate_student_dto.g.dart';

/// ReactivateStudentDto
///
/// Properties:
/// * [circleId]
@BuiltValue()
abstract class ReactivateStudentDto
    implements Built<ReactivateStudentDto, ReactivateStudentDtoBuilder> {
  @BuiltValueField(wireName: r'circleId')
  String get circleId;

  ReactivateStudentDto._();

  factory ReactivateStudentDto([void updates(ReactivateStudentDtoBuilder b)]) =
      _$ReactivateStudentDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReactivateStudentDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReactivateStudentDto> get serializer =>
      _$ReactivateStudentDtoSerializer();
}

class _$ReactivateStudentDtoSerializer
    implements PrimitiveSerializer<ReactivateStudentDto> {
  @override
  final Iterable<Type> types = const [
    ReactivateStudentDto,
    _$ReactivateStudentDto,
  ];

  @override
  final String wireName = r'ReactivateStudentDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReactivateStudentDto object, {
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
    ReactivateStudentDto object, {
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
    required ReactivateStudentDtoBuilder result,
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
  ReactivateStudentDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReactivateStudentDtoBuilder();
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
