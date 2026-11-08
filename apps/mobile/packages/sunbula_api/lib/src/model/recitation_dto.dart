//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:sunbula_api/src/model/correct_recitation_dto_mistakes_inner.dart';
import 'package:sunbula_api/src/model/correct_recitation_dto_from.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'recitation_dto.g.dart';

/// RecitationDto
///
/// Properties:
/// * [id]
/// * [studentId]
/// * [circleId]
/// * [mosqueId]
/// * [sessionId]
/// * [from]
/// * [to]
/// * [grade]
/// * [note]
/// * [mistakes]
/// * [pages]
/// * [recordedBy]
/// * [recordedAt]
/// * [updatedAt]
@BuiltValue()
abstract class RecitationDto
    implements Built<RecitationDto, RecitationDtoBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  @BuiltValueField(wireName: r'circleId')
  String get circleId;

  @BuiltValueField(wireName: r'mosqueId')
  String get mosqueId;

  @BuiltValueField(wireName: r'sessionId')
  String? get sessionId;

  @BuiltValueField(wireName: r'from')
  CorrectRecitationDtoFrom get from;

  @BuiltValueField(wireName: r'to')
  CorrectRecitationDtoFrom get to;

  @BuiltValueField(wireName: r'grade')
  RecitationDtoGradeEnum get grade;
  // enum gradeEnum {  EXCELLENT,  VERY_GOOD,  GOOD,  REPEAT,  };

  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'mistakes')
  BuiltList<CorrectRecitationDtoMistakesInner> get mistakes;

  @BuiltValueField(wireName: r'pages')
  BuiltList<int> get pages;

  @BuiltValueField(wireName: r'recordedBy')
  String get recordedBy;

  @BuiltValueField(wireName: r'recordedAt')
  String get recordedAt;

  @BuiltValueField(wireName: r'updatedAt')
  String get updatedAt;

  RecitationDto._();

  factory RecitationDto([void updates(RecitationDtoBuilder b)]) =
      _$RecitationDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RecitationDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RecitationDto> get serializer =>
      _$RecitationDtoSerializer();
}

class _$RecitationDtoSerializer implements PrimitiveSerializer<RecitationDto> {
  @override
  final Iterable<Type> types = const [RecitationDto, _$RecitationDto];

  @override
  final String wireName = r'RecitationDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RecitationDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'studentId';
    yield serializers.serialize(
      object.studentId,
      specifiedType: const FullType(String),
    );
    yield r'circleId';
    yield serializers.serialize(
      object.circleId,
      specifiedType: const FullType(String),
    );
    yield r'mosqueId';
    yield serializers.serialize(
      object.mosqueId,
      specifiedType: const FullType(String),
    );
    yield r'sessionId';
    yield object.sessionId == null
        ? null
        : serializers.serialize(
            object.sessionId,
            specifiedType: const FullType.nullable(String),
          );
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
      specifiedType: const FullType(RecitationDtoGradeEnum),
    );
    yield r'note';
    yield object.note == null
        ? null
        : serializers.serialize(
            object.note,
            specifiedType: const FullType.nullable(String),
          );
    yield r'mistakes';
    yield serializers.serialize(
      object.mistakes,
      specifiedType: const FullType(BuiltList, [
        FullType(CorrectRecitationDtoMistakesInner),
      ]),
    );
    yield r'pages';
    yield serializers.serialize(
      object.pages,
      specifiedType: const FullType(BuiltList, [FullType(int)]),
    );
    yield r'recordedBy';
    yield serializers.serialize(
      object.recordedBy,
      specifiedType: const FullType(String),
    );
    yield r'recordedAt';
    yield serializers.serialize(
      object.recordedAt,
      specifiedType: const FullType(String),
    );
    yield r'updatedAt';
    yield serializers.serialize(
      object.updatedAt,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RecitationDto object, {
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
    required RecitationDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.id = valueDes;
          break;
        case r'studentId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.studentId = valueDes;
          break;
        case r'circleId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.circleId = valueDes;
          break;
        case r'mosqueId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.mosqueId = valueDes;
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
                    specifiedType: const FullType(RecitationDtoGradeEnum),
                  )
                  as RecitationDtoGradeEnum;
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
        case r'pages':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [FullType(int)]),
                  )
                  as BuiltList<int>;
          result.pages.replace(valueDes);
          break;
        case r'recordedBy':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.recordedBy = valueDes;
          break;
        case r'recordedAt':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.recordedAt = valueDes;
          break;
        case r'updatedAt':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.updatedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RecitationDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RecitationDtoBuilder();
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

class RecitationDtoGradeEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'EXCELLENT')
  static const RecitationDtoGradeEnum EXCELLENT =
      _$recitationDtoGradeEnum_EXCELLENT;
  @BuiltValueEnumConst(wireName: r'VERY_GOOD')
  static const RecitationDtoGradeEnum VERY_GOOD =
      _$recitationDtoGradeEnum_VERY_GOOD;
  @BuiltValueEnumConst(wireName: r'GOOD')
  static const RecitationDtoGradeEnum GOOD = _$recitationDtoGradeEnum_GOOD;
  @BuiltValueEnumConst(wireName: r'REPEAT')
  static const RecitationDtoGradeEnum REPEAT = _$recitationDtoGradeEnum_REPEAT;

  static Serializer<RecitationDtoGradeEnum> get serializer =>
      _$recitationDtoGradeEnumSerializer;

  const RecitationDtoGradeEnum._(String name) : super(name);

  static BuiltSet<RecitationDtoGradeEnum> get values =>
      _$recitationDtoGradeEnumValues;
  static RecitationDtoGradeEnum valueOf(String name) =>
      _$recitationDtoGradeEnumValueOf(name);
}
