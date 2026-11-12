//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:sunbula_api/src/model/create_paper_history_dto_entries_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'create_paper_history_dto.g.dart';

/// CreatePaperHistoryDto
///
/// Properties:
/// * [entries]
@BuiltValue()
abstract class CreatePaperHistoryDto
    implements Built<CreatePaperHistoryDto, CreatePaperHistoryDtoBuilder> {
  @BuiltValueField(wireName: r'entries')
  BuiltList<CreatePaperHistoryDtoEntriesInner> get entries;

  CreatePaperHistoryDto._();

  factory CreatePaperHistoryDto([
    void updates(CreatePaperHistoryDtoBuilder b),
  ]) = _$CreatePaperHistoryDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CreatePaperHistoryDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CreatePaperHistoryDto> get serializer =>
      _$CreatePaperHistoryDtoSerializer();
}

class _$CreatePaperHistoryDtoSerializer
    implements PrimitiveSerializer<CreatePaperHistoryDto> {
  @override
  final Iterable<Type> types = const [
    CreatePaperHistoryDto,
    _$CreatePaperHistoryDto,
  ];

  @override
  final String wireName = r'CreatePaperHistoryDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CreatePaperHistoryDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'entries';
    yield serializers.serialize(
      object.entries,
      specifiedType: const FullType(BuiltList, [
        FullType(CreatePaperHistoryDtoEntriesInner),
      ]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CreatePaperHistoryDto object, {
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
    required CreatePaperHistoryDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'entries':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(CreatePaperHistoryDtoEntriesInner),
                    ]),
                  )
                  as BuiltList<CreatePaperHistoryDtoEntriesInner>;
          result.entries.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CreatePaperHistoryDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CreatePaperHistoryDtoBuilder();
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
