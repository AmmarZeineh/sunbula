//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'assign_teacher_dto.g.dart';

/// AssignTeacherDto
///
/// Properties:
/// * [teacherPhone]
/// * [teacherName]
@BuiltValue()
abstract class AssignTeacherDto
    implements Built<AssignTeacherDto, AssignTeacherDtoBuilder> {
  @BuiltValueField(wireName: r'teacherPhone')
  String get teacherPhone;

  @BuiltValueField(wireName: r'teacherName')
  String get teacherName;

  AssignTeacherDto._();

  factory AssignTeacherDto([void updates(AssignTeacherDtoBuilder b)]) =
      _$AssignTeacherDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AssignTeacherDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AssignTeacherDto> get serializer =>
      _$AssignTeacherDtoSerializer();
}

class _$AssignTeacherDtoSerializer
    implements PrimitiveSerializer<AssignTeacherDto> {
  @override
  final Iterable<Type> types = const [AssignTeacherDto, _$AssignTeacherDto];

  @override
  final String wireName = r'AssignTeacherDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AssignTeacherDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'teacherPhone';
    yield serializers.serialize(
      object.teacherPhone,
      specifiedType: const FullType(String),
    );
    yield r'teacherName';
    yield serializers.serialize(
      object.teacherName,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AssignTeacherDto object, {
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
    required AssignTeacherDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'teacherPhone':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.teacherPhone = valueDes;
          break;
        case r'teacherName':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.teacherName = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AssignTeacherDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AssignTeacherDtoBuilder();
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
