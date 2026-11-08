//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'needs_attention_dto_missed_sessions_inner.g.dart';

/// NeedsAttentionDtoMissedSessionsInner
///
/// Properties:
/// * [circleId]
/// * [name]
/// * [date]
@BuiltValue()
abstract class NeedsAttentionDtoMissedSessionsInner
    implements
        Built<
          NeedsAttentionDtoMissedSessionsInner,
          NeedsAttentionDtoMissedSessionsInnerBuilder
        > {
  @BuiltValueField(wireName: r'circleId')
  String get circleId;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'date')
  String get date;

  NeedsAttentionDtoMissedSessionsInner._();

  factory NeedsAttentionDtoMissedSessionsInner([
    void updates(NeedsAttentionDtoMissedSessionsInnerBuilder b),
  ]) = _$NeedsAttentionDtoMissedSessionsInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(NeedsAttentionDtoMissedSessionsInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<NeedsAttentionDtoMissedSessionsInner> get serializer =>
      _$NeedsAttentionDtoMissedSessionsInnerSerializer();
}

class _$NeedsAttentionDtoMissedSessionsInnerSerializer
    implements PrimitiveSerializer<NeedsAttentionDtoMissedSessionsInner> {
  @override
  final Iterable<Type> types = const [
    NeedsAttentionDtoMissedSessionsInner,
    _$NeedsAttentionDtoMissedSessionsInner,
  ];

  @override
  final String wireName = r'NeedsAttentionDtoMissedSessionsInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NeedsAttentionDtoMissedSessionsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'circleId';
    yield serializers.serialize(
      object.circleId,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'date';
    yield serializers.serialize(
      object.date,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    NeedsAttentionDtoMissedSessionsInner object, {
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
    required NeedsAttentionDtoMissedSessionsInnerBuilder result,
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
        case r'name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.name = valueDes;
          break;
        case r'date':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.date = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  NeedsAttentionDtoMissedSessionsInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NeedsAttentionDtoMissedSessionsInnerBuilder();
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
