//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:sunbula_api/src/model/correct_recitation_dto_mistakes_inner.dart';
import 'package:sunbula_api/src/model/correct_recitation_dto_from.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'submit_recitation_dto.g.dart';

/// SubmitRecitationDto
///
/// Properties:
/// * [from]
/// * [to]
/// * [grade]
/// * [note]
/// * [mistakes]
/// * [idempotencyKey]
/// * [sessionId]
/// * [sessionDate]
/// * [recordedAt]
@BuiltValue()
abstract class SubmitRecitationDto
    implements Built<SubmitRecitationDto, SubmitRecitationDtoBuilder> {
  @BuiltValueField(wireName: r'from')
  CorrectRecitationDtoFrom get from;

  @BuiltValueField(wireName: r'to')
  CorrectRecitationDtoFrom get to;

  @BuiltValueField(wireName: r'grade')
  SubmitRecitationDtoGradeEnum get grade;
  // enum gradeEnum {  EXCELLENT,  VERY_GOOD,  GOOD,  REPEAT,  };

  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'mistakes')
  BuiltList<CorrectRecitationDtoMistakesInner> get mistakes;

  @BuiltValueField(wireName: r'idempotencyKey')
  String get idempotencyKey;

  @BuiltValueField(wireName: r'sessionId')
  String? get sessionId;

  @BuiltValueField(wireName: r'sessionDate')
  String? get sessionDate;

  @BuiltValueField(wireName: r'recordedAt')
  DateTime? get recordedAt;

  SubmitRecitationDto._();

  factory SubmitRecitationDto([void updates(SubmitRecitationDtoBuilder b)]) =
      _$SubmitRecitationDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SubmitRecitationDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SubmitRecitationDto> get serializer =>
      _$SubmitRecitationDtoSerializer();
}

class _$SubmitRecitationDtoSerializer
    implements PrimitiveSerializer<SubmitRecitationDto> {
  @override
  final Iterable<Type> types = const [
    SubmitRecitationDto,
    _$SubmitRecitationDto,
  ];

  @override
  final String wireName = r'SubmitRecitationDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SubmitRecitationDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'from';
    yield serializers.serialize(
      object.from,
      specifiedType: const FullType(CorrectRecitationDtoFrom),
    );
    yield r'to';
    yield serializers.serialize(
      object.to,
      specifiedType: const FullType(CorrectRecitationDtoFrom),
    );
    yield r'grade';
    yield serializers.serialize(
      object.grade,
      specifiedType: const FullType(SubmitRecitationDtoGradeEnum),
    );
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType(String),
      );
    }
    yield r'mistakes';
    yield serializers.serialize(
      object.mistakes,
      specifiedType: const FullType(BuiltList, [
        FullType(CorrectRecitationDtoMistakesInner),
      ]),
    );
    yield r'idempotencyKey';
    yield serializers.serialize(
      object.idempotencyKey,
      specifiedType: const FullType(String),
    );
    if (object.sessionId != null) {
      yield r'sessionId';
      yield serializers.serialize(
        object.sessionId,
        specifiedType: const FullType(String),
      );
    }
    if (object.sessionDate != null) {
      yield r'sessionDate';
      yield serializers.serialize(
        object.sessionDate,
        specifiedType: const FullType(String),
      );
    }
    if (object.recordedAt != null) {
      yield r'recordedAt';
      yield serializers.serialize(
        object.recordedAt,
        specifiedType: const FullType(DateTime),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SubmitRecitationDto object, {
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
    required SubmitRecitationDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'from':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(CorrectRecitationDtoFrom),
                  )
                  as CorrectRecitationDtoFrom;
          result.from.replace(valueDes);
          break;
        case r'to':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(CorrectRecitationDtoFrom),
                  )
                  as CorrectRecitationDtoFrom;
          result.to.replace(valueDes);
          break;
        case r'grade':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(SubmitRecitationDtoGradeEnum),
                  )
                  as SubmitRecitationDtoGradeEnum;
          result.grade = valueDes;
          break;
        case r'note':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        case r'mistakes':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(CorrectRecitationDtoMistakesInner),
                    ]),
                  )
                  as BuiltList<CorrectRecitationDtoMistakesInner>;
          result.mistakes.replace(valueDes);
          break;
        case r'idempotencyKey':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.idempotencyKey = valueDes;
          break;
        case r'sessionId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.sessionId = valueDes;
          break;
        case r'sessionDate':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.sessionDate = valueDes;
          break;
        case r'recordedAt':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(DateTime),
                  )
                  as DateTime?;
          if (valueDes == null) continue;
          result.recordedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SubmitRecitationDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SubmitRecitationDtoBuilder();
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

class SubmitRecitationDtoGradeEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'EXCELLENT')
  static const SubmitRecitationDtoGradeEnum EXCELLENT =
      _$submitRecitationDtoGradeEnum_EXCELLENT;
  @BuiltValueEnumConst(wireName: r'VERY_GOOD')
  static const SubmitRecitationDtoGradeEnum VERY_GOOD =
      _$submitRecitationDtoGradeEnum_VERY_GOOD;
  @BuiltValueEnumConst(wireName: r'GOOD')
  static const SubmitRecitationDtoGradeEnum GOOD =
      _$submitRecitationDtoGradeEnum_GOOD;
  @BuiltValueEnumConst(wireName: r'REPEAT')
  static const SubmitRecitationDtoGradeEnum REPEAT =
      _$submitRecitationDtoGradeEnum_REPEAT;

  static Serializer<SubmitRecitationDtoGradeEnum> get serializer =>
      _$submitRecitationDtoGradeEnumSerializer;

  const SubmitRecitationDtoGradeEnum._(String name) : super(name);

  static BuiltSet<SubmitRecitationDtoGradeEnum> get values =>
      _$submitRecitationDtoGradeEnumValues;
  static SubmitRecitationDtoGradeEnum valueOf(String name) =>
      _$submitRecitationDtoGradeEnumValueOf(name);
}
