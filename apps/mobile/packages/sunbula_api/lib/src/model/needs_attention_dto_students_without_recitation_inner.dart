//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'needs_attention_dto_students_without_recitation_inner.g.dart';

/// NeedsAttentionDtoStudentsWithoutRecitationInner
///
/// Properties:
/// * [studentId]
/// * [name]
/// * [circleName]
/// * [lastRecitationAt]
@BuiltValue()
abstract class NeedsAttentionDtoStudentsWithoutRecitationInner
    implements
        Built<
          NeedsAttentionDtoStudentsWithoutRecitationInner,
          NeedsAttentionDtoStudentsWithoutRecitationInnerBuilder
        > {
  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'circleName')
  String get circleName;

  @BuiltValueField(wireName: r'lastRecitationAt')
  String? get lastRecitationAt;

  NeedsAttentionDtoStudentsWithoutRecitationInner._();

  factory NeedsAttentionDtoStudentsWithoutRecitationInner([
    void updates(NeedsAttentionDtoStudentsWithoutRecitationInnerBuilder b),
  ]) = _$NeedsAttentionDtoStudentsWithoutRecitationInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(
    NeedsAttentionDtoStudentsWithoutRecitationInnerBuilder b,
  ) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<NeedsAttentionDtoStudentsWithoutRecitationInner>
  get serializer =>
      _$NeedsAttentionDtoStudentsWithoutRecitationInnerSerializer();
}

class _$NeedsAttentionDtoStudentsWithoutRecitationInnerSerializer
    implements
        PrimitiveSerializer<NeedsAttentionDtoStudentsWithoutRecitationInner> {
  @override
  final Iterable<Type> types = const [
    NeedsAttentionDtoStudentsWithoutRecitationInner,
    _$NeedsAttentionDtoStudentsWithoutRecitationInner,
  ];

  @override
  final String wireName = r'NeedsAttentionDtoStudentsWithoutRecitationInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NeedsAttentionDtoStudentsWithoutRecitationInner object, {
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
    yield r'lastRecitationAt';
    yield object.lastRecitationAt == null
        ? null
        : serializers.serialize(
            object.lastRecitationAt,
            specifiedType: const FullType.nullable(String),
          );
  }

  @override
  Object serialize(
    Serializers serializers,
    NeedsAttentionDtoStudentsWithoutRecitationInner object, {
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
    required NeedsAttentionDtoStudentsWithoutRecitationInnerBuilder result,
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
        case r'lastRecitationAt':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.lastRecitationAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  NeedsAttentionDtoStudentsWithoutRecitationInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NeedsAttentionDtoStudentsWithoutRecitationInnerBuilder();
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
