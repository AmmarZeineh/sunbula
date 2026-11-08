//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'rename_student_dto.g.dart';

/// RenameStudentDto
///
/// Properties:
/// * [fullName]
@BuiltValue()
abstract class RenameStudentDto
    implements Built<RenameStudentDto, RenameStudentDtoBuilder> {
  @BuiltValueField(wireName: r'fullName')
  String get fullName;

  RenameStudentDto._();

  factory RenameStudentDto([void updates(RenameStudentDtoBuilder b)]) =
      _$RenameStudentDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RenameStudentDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RenameStudentDto> get serializer =>
      _$RenameStudentDtoSerializer();
}

class _$RenameStudentDtoSerializer
    implements PrimitiveSerializer<RenameStudentDto> {
  @override
  final Iterable<Type> types = const [RenameStudentDto, _$RenameStudentDto];

  @override
  final String wireName = r'RenameStudentDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RenameStudentDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'fullName';
    yield serializers.serialize(
      object.fullName,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RenameStudentDto object, {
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
    required RenameStudentDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'fullName':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.fullName = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RenameStudentDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RenameStudentDtoBuilder();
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
