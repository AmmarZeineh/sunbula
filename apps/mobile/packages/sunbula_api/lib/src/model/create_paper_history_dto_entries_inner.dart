//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'create_paper_history_dto_entries_inner.g.dart';

/// CreatePaperHistoryDtoEntriesInner
///
/// Properties:
/// * [kind]
/// * [number]
@BuiltValue()
abstract class CreatePaperHistoryDtoEntriesInner
    implements
        Built<
          CreatePaperHistoryDtoEntriesInner,
          CreatePaperHistoryDtoEntriesInnerBuilder
        > {
  @BuiltValueField(wireName: r'kind')
  CreatePaperHistoryDtoEntriesInnerKindEnum get kind;
  // enum kindEnum {  JUZ,  SURAH,  };

  @BuiltValueField(wireName: r'number')
  int get number;

  CreatePaperHistoryDtoEntriesInner._();

  factory CreatePaperHistoryDtoEntriesInner([
    void updates(CreatePaperHistoryDtoEntriesInnerBuilder b),
  ]) = _$CreatePaperHistoryDtoEntriesInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CreatePaperHistoryDtoEntriesInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CreatePaperHistoryDtoEntriesInner> get serializer =>
      _$CreatePaperHistoryDtoEntriesInnerSerializer();
}

class _$CreatePaperHistoryDtoEntriesInnerSerializer
    implements PrimitiveSerializer<CreatePaperHistoryDtoEntriesInner> {
  @override
  final Iterable<Type> types = const [
    CreatePaperHistoryDtoEntriesInner,
    _$CreatePaperHistoryDtoEntriesInner,
  ];

  @override
  final String wireName = r'CreatePaperHistoryDtoEntriesInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CreatePaperHistoryDtoEntriesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(CreatePaperHistoryDtoEntriesInnerKindEnum),
    );
    yield r'number';
    yield serializers.serialize(
      object.number,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CreatePaperHistoryDtoEntriesInner object, {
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
    required CreatePaperHistoryDtoEntriesInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'kind':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(
                      CreatePaperHistoryDtoEntriesInnerKindEnum,
                    ),
                  )
                  as CreatePaperHistoryDtoEntriesInnerKindEnum;
          result.kind = valueDes;
          break;
        case r'number':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.number = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CreatePaperHistoryDtoEntriesInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CreatePaperHistoryDtoEntriesInnerBuilder();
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

class CreatePaperHistoryDtoEntriesInnerKindEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'JUZ')
  static const CreatePaperHistoryDtoEntriesInnerKindEnum JUZ =
      _$createPaperHistoryDtoEntriesInnerKindEnum_JUZ;
  @BuiltValueEnumConst(wireName: r'SURAH')
  static const CreatePaperHistoryDtoEntriesInnerKindEnum SURAH =
      _$createPaperHistoryDtoEntriesInnerKindEnum_SURAH;

  static Serializer<CreatePaperHistoryDtoEntriesInnerKindEnum> get serializer =>
      _$createPaperHistoryDtoEntriesInnerKindEnumSerializer;

  const CreatePaperHistoryDtoEntriesInnerKindEnum._(String name) : super(name);

  static BuiltSet<CreatePaperHistoryDtoEntriesInnerKindEnum> get values =>
      _$createPaperHistoryDtoEntriesInnerKindEnumValues;
  static CreatePaperHistoryDtoEntriesInnerKindEnum valueOf(String name) =>
      _$createPaperHistoryDtoEntriesInnerKindEnumValueOf(name);
}
