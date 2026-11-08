//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'student_progress_dto_sources.g.dart';

/// StudentProgressDtoSources
///
/// Properties:
/// * [app]
/// * [paper]
@BuiltValue()
abstract class StudentProgressDtoSources
    implements
        Built<StudentProgressDtoSources, StudentProgressDtoSourcesBuilder> {
  @BuiltValueField(wireName: r'app')
  int get app;

  @BuiltValueField(wireName: r'paper')
  int get paper;

  StudentProgressDtoSources._();

  factory StudentProgressDtoSources([
    void updates(StudentProgressDtoSourcesBuilder b),
  ]) = _$StudentProgressDtoSources;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StudentProgressDtoSourcesBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StudentProgressDtoSources> get serializer =>
      _$StudentProgressDtoSourcesSerializer();
}

class _$StudentProgressDtoSourcesSerializer
    implements PrimitiveSerializer<StudentProgressDtoSources> {
  @override
  final Iterable<Type> types = const [
    StudentProgressDtoSources,
    _$StudentProgressDtoSources,
  ];

  @override
  final String wireName = r'StudentProgressDtoSources';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StudentProgressDtoSources object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'app';
    yield serializers.serialize(object.app, specifiedType: const FullType(int));
    yield r'paper';
    yield serializers.serialize(
      object.paper,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StudentProgressDtoSources object, {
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
    required StudentProgressDtoSourcesBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'app':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.app = valueDes;
          break;
        case r'paper':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.paper = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StudentProgressDtoSources deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StudentProgressDtoSourcesBuilder();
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
