//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'needs_attention_dto_frequent_absences_inner.g.dart';

/// NeedsAttentionDtoFrequentAbsencesInner
///
/// Properties:
/// * [studentId]
/// * [name]
/// * [circleName]
/// * [absences]
@BuiltValue()
abstract class NeedsAttentionDtoFrequentAbsencesInner
    implements
        Built<
          NeedsAttentionDtoFrequentAbsencesInner,
          NeedsAttentionDtoFrequentAbsencesInnerBuilder
        > {
  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'circleName')
  String get circleName;

  @BuiltValueField(wireName: r'absences')
  int get absences;

  NeedsAttentionDtoFrequentAbsencesInner._();

  factory NeedsAttentionDtoFrequentAbsencesInner([
    void updates(NeedsAttentionDtoFrequentAbsencesInnerBuilder b),
  ]) = _$NeedsAttentionDtoFrequentAbsencesInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(NeedsAttentionDtoFrequentAbsencesInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<NeedsAttentionDtoFrequentAbsencesInner> get serializer =>
      _$NeedsAttentionDtoFrequentAbsencesInnerSerializer();
}

class _$NeedsAttentionDtoFrequentAbsencesInnerSerializer
    implements PrimitiveSerializer<NeedsAttentionDtoFrequentAbsencesInner> {
  @override
  final Iterable<Type> types = const [
    NeedsAttentionDtoFrequentAbsencesInner,
    _$NeedsAttentionDtoFrequentAbsencesInner,
  ];

  @override
  final String wireName = r'NeedsAttentionDtoFrequentAbsencesInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NeedsAttentionDtoFrequentAbsencesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'studentId';
    yield serializers.serialize(
      object.studentId,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'circleName';
    yield serializers.serialize(
      object.circleName,
      specifiedType: const FullType(String),
    );
    yield r'absences';
    yield serializers.serialize(
      object.absences,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    NeedsAttentionDtoFrequentAbsencesInner object, {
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
    required NeedsAttentionDtoFrequentAbsencesInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'studentId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.studentId = valueDes;
          break;
        case r'name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.name = valueDes;
          break;
        case r'circleName':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.circleName = valueDes;
          break;
        case r'absences':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.absences = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  NeedsAttentionDtoFrequentAbsencesInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NeedsAttentionDtoFrequentAbsencesInnerBuilder();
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
