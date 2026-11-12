//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sunbula_api/src/model/needs_attention_dto_students_without_recitation_inner.dart';
import 'package:built_collection/built_collection.dart';
import 'package:sunbula_api/src/model/needs_attention_dto_missed_sessions_inner.dart';
import 'package:sunbula_api/src/model/needs_attention_dto_frequent_absences_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'needs_attention_dto.g.dart';

/// NeedsAttentionDto
///
/// Properties:
/// * [studentsWithoutRecitation]
/// * [frequentAbsences]
/// * [missedSessions]
@BuiltValue()
abstract class NeedsAttentionDto
    implements Built<NeedsAttentionDto, NeedsAttentionDtoBuilder> {
  @BuiltValueField(wireName: r'studentsWithoutRecitation')
  BuiltList<NeedsAttentionDtoStudentsWithoutRecitationInner>
  get studentsWithoutRecitation;

  @BuiltValueField(wireName: r'frequentAbsences')
  BuiltList<NeedsAttentionDtoFrequentAbsencesInner> get frequentAbsences;

  @BuiltValueField(wireName: r'missedSessions')
  BuiltList<NeedsAttentionDtoMissedSessionsInner> get missedSessions;

  NeedsAttentionDto._();

  factory NeedsAttentionDto([void updates(NeedsAttentionDtoBuilder b)]) =
      _$NeedsAttentionDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(NeedsAttentionDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<NeedsAttentionDto> get serializer =>
      _$NeedsAttentionDtoSerializer();
}

class _$NeedsAttentionDtoSerializer
    implements PrimitiveSerializer<NeedsAttentionDto> {
  @override
  final Iterable<Type> types = const [NeedsAttentionDto, _$NeedsAttentionDto];

  @override
  final String wireName = r'NeedsAttentionDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NeedsAttentionDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'studentsWithoutRecitation';
    yield serializers.serialize(
      object.studentsWithoutRecitation,
      specifiedType: const FullType(BuiltList, [
        FullType(NeedsAttentionDtoStudentsWithoutRecitationInner),
      ]),
    );
    yield r'frequentAbsences';
    yield serializers.serialize(
      object.frequentAbsences,
      specifiedType: const FullType(BuiltList, [
        FullType(NeedsAttentionDtoFrequentAbsencesInner),
      ]),
    );
    yield r'missedSessions';
    yield serializers.serialize(
      object.missedSessions,
      specifiedType: const FullType(BuiltList, [
        FullType(NeedsAttentionDtoMissedSessionsInner),
      ]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    NeedsAttentionDto object, {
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
    required NeedsAttentionDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'studentsWithoutRecitation':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(NeedsAttentionDtoStudentsWithoutRecitationInner),
                    ]),
                  )
                  as BuiltList<NeedsAttentionDtoStudentsWithoutRecitationInner>;
          result.studentsWithoutRecitation.replace(valueDes);
          break;
        case r'frequentAbsences':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(NeedsAttentionDtoFrequentAbsencesInner),
                    ]),
                  )
                  as BuiltList<NeedsAttentionDtoFrequentAbsencesInner>;
          result.frequentAbsences.replace(valueDes);
          break;
        case r'missedSessions':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(NeedsAttentionDtoMissedSessionsInner),
                    ]),
                  )
                  as BuiltList<NeedsAttentionDtoMissedSessionsInner>;
          result.missedSessions.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  NeedsAttentionDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NeedsAttentionDtoBuilder();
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
