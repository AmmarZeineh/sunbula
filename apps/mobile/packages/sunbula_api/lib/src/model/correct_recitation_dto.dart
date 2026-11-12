//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:sunbula_api/src/model/correct_recitation_dto_mistakes_inner.dart';
import 'package:sunbula_api/src/model/correct_recitation_dto_from.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'correct_recitation_dto.g.dart';

/// CorrectRecitationDto
///
/// Properties:
/// * [from]
/// * [to]
/// * [grade]
/// * [note]
/// * [mistakes]
@BuiltValue()
abstract class CorrectRecitationDto
    implements Built<CorrectRecitationDto, CorrectRecitationDtoBuilder> {
  @BuiltValueField(wireName: r'from')
  CorrectRecitationDtoFrom get from;

  @BuiltValueField(wireName: r'to')
  CorrectRecitationDtoFrom get to;

  @BuiltValueField(wireName: r'grade')
  CorrectRecitationDtoGradeEnum get grade;
  // enum gradeEnum {  EXCELLENT,  VERY_GOOD,  GOOD,  REPEAT,  };

  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'mistakes')
  BuiltList<CorrectRecitationDtoMistakesInner> get mistakes;

  CorrectRecitationDto._();

  factory CorrectRecitationDto([void updates(CorrectRecitationDtoBuilder b)]) =
      _$CorrectRecitationDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CorrectRecitationDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CorrectRecitationDto> get serializer =>
      _$CorrectRecitationDtoSerializer();
}

class _$CorrectRecitationDtoSerializer
    implements PrimitiveSerializer<CorrectRecitationDto> {
  @override
  final Iterable<Type> types = const [
    CorrectRecitationDto,
    _$CorrectRecitationDto,
  ];

  @override
  final String wireName = r'CorrectRecitationDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CorrectRecitationDto object, {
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
      specifiedType: const FullType(CorrectRecitationDtoGradeEnum),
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
  }

  @override
  Object serialize(
    Serializers serializers,
    CorrectRecitationDto object, {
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
    required CorrectRecitationDtoBuilder result,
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
                    specifiedType: const FullType(
                      CorrectRecitationDtoGradeEnum,
                    ),
                  )
                  as CorrectRecitationDtoGradeEnum;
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CorrectRecitationDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CorrectRecitationDtoBuilder();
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

class CorrectRecitationDtoGradeEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'EXCELLENT')
  static const CorrectRecitationDtoGradeEnum EXCELLENT =
      _$correctRecitationDtoGradeEnum_EXCELLENT;
  @BuiltValueEnumConst(wireName: r'VERY_GOOD')
  static const CorrectRecitationDtoGradeEnum VERY_GOOD =
      _$correctRecitationDtoGradeEnum_VERY_GOOD;
  @BuiltValueEnumConst(wireName: r'GOOD')
  static const CorrectRecitationDtoGradeEnum GOOD =
      _$correctRecitationDtoGradeEnum_GOOD;
  @BuiltValueEnumConst(wireName: r'REPEAT')
  static const CorrectRecitationDtoGradeEnum REPEAT =
      _$correctRecitationDtoGradeEnum_REPEAT;

  static Serializer<CorrectRecitationDtoGradeEnum> get serializer =>
      _$correctRecitationDtoGradeEnumSerializer;

  const CorrectRecitationDtoGradeEnum._(String name) : super(name);

  static BuiltSet<CorrectRecitationDtoGradeEnum> get values =>
      _$correctRecitationDtoGradeEnumValues;
  static CorrectRecitationDtoGradeEnum valueOf(String name) =>
      _$correctRecitationDtoGradeEnumValueOf(name);
}
