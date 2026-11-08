//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'correct_recitation_dto_mistakes_inner.g.dart';

/// CorrectRecitationDtoMistakesInner
///
/// Properties:
/// * [surah]
/// * [ayah]
/// * [word]
/// * [type]
@BuiltValue()
abstract class CorrectRecitationDtoMistakesInner
    implements
        Built<
          CorrectRecitationDtoMistakesInner,
          CorrectRecitationDtoMistakesInnerBuilder
        > {
  @BuiltValueField(wireName: r'surah')
  int get surah;

  @BuiltValueField(wireName: r'ayah')
  int get ayah;

  @BuiltValueField(wireName: r'word')
  int get word;

  @BuiltValueField(wireName: r'type')
  CorrectRecitationDtoMistakesInnerTypeEnum get type;
  // enum typeEnum {  FORGOT,  DIACRITICS,  PRONUNCIATION,  HESITATION,  TAJWEED,  PROMPTED,  };

  CorrectRecitationDtoMistakesInner._();

  factory CorrectRecitationDtoMistakesInner([
    void updates(CorrectRecitationDtoMistakesInnerBuilder b),
  ]) = _$CorrectRecitationDtoMistakesInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CorrectRecitationDtoMistakesInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CorrectRecitationDtoMistakesInner> get serializer =>
      _$CorrectRecitationDtoMistakesInnerSerializer();
}

class _$CorrectRecitationDtoMistakesInnerSerializer
    implements PrimitiveSerializer<CorrectRecitationDtoMistakesInner> {
  @override
  final Iterable<Type> types = const [
    CorrectRecitationDtoMistakesInner,
    _$CorrectRecitationDtoMistakesInner,
  ];

  @override
  final String wireName = r'CorrectRecitationDtoMistakesInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CorrectRecitationDtoMistakesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'surah';
    yield serializers.serialize(
      object.surah,
      specifiedType: const FullType(int),
    );
    yield r'ayah';
    yield serializers.serialize(
      object.ayah,
      specifiedType: const FullType(int),
    );
    yield r'word';
    yield serializers.serialize(
      object.word,
      specifiedType: const FullType(int),
    );
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(CorrectRecitationDtoMistakesInnerTypeEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CorrectRecitationDtoMistakesInner object, {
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
    required CorrectRecitationDtoMistakesInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'surah':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.surah = valueDes;
          break;
        case r'ayah':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.ayah = valueDes;
          break;
        case r'word':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.word = valueDes;
          break;
        case r'type':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(
                      CorrectRecitationDtoMistakesInnerTypeEnum,
                    ),
                  )
                  as CorrectRecitationDtoMistakesInnerTypeEnum;
          result.type = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CorrectRecitationDtoMistakesInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CorrectRecitationDtoMistakesInnerBuilder();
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

class CorrectRecitationDtoMistakesInnerTypeEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'FORGOT')
  static const CorrectRecitationDtoMistakesInnerTypeEnum FORGOT =
      _$correctRecitationDtoMistakesInnerTypeEnum_FORGOT;
  @BuiltValueEnumConst(wireName: r'DIACRITICS')
  static const CorrectRecitationDtoMistakesInnerTypeEnum DIACRITICS =
      _$correctRecitationDtoMistakesInnerTypeEnum_DIACRITICS;
  @BuiltValueEnumConst(wireName: r'PRONUNCIATION')
  static const CorrectRecitationDtoMistakesInnerTypeEnum PRONUNCIATION =
      _$correctRecitationDtoMistakesInnerTypeEnum_PRONUNCIATION;
  @BuiltValueEnumConst(wireName: r'HESITATION')
  static const CorrectRecitationDtoMistakesInnerTypeEnum HESITATION =
      _$correctRecitationDtoMistakesInnerTypeEnum_HESITATION;
  @BuiltValueEnumConst(wireName: r'TAJWEED')
  static const CorrectRecitationDtoMistakesInnerTypeEnum TAJWEED =
      _$correctRecitationDtoMistakesInnerTypeEnum_TAJWEED;
  @BuiltValueEnumConst(wireName: r'PROMPTED')
  static const CorrectRecitationDtoMistakesInnerTypeEnum PROMPTED =
      _$correctRecitationDtoMistakesInnerTypeEnum_PROMPTED;

  static Serializer<CorrectRecitationDtoMistakesInnerTypeEnum> get serializer =>
      _$correctRecitationDtoMistakesInnerTypeEnumSerializer;

  const CorrectRecitationDtoMistakesInnerTypeEnum._(String name) : super(name);

  static BuiltSet<CorrectRecitationDtoMistakesInnerTypeEnum> get values =>
      _$correctRecitationDtoMistakesInnerTypeEnumValues;
  static CorrectRecitationDtoMistakesInnerTypeEnum valueOf(String name) =>
      _$correctRecitationDtoMistakesInnerTypeEnumValueOf(name);
}
