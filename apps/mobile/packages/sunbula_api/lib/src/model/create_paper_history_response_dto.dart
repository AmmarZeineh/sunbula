//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sunbula_api/src/model/paper_history_entry_dto.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'create_paper_history_response_dto.g.dart';

/// CreatePaperHistoryResponseDto
///
/// Properties:
/// * [entries]
@BuiltValue()
abstract class CreatePaperHistoryResponseDto
    implements
        Built<
          CreatePaperHistoryResponseDto,
          CreatePaperHistoryResponseDtoBuilder
        > {
  @BuiltValueField(wireName: r'entries')
  BuiltList<PaperHistoryEntryDto> get entries;

  CreatePaperHistoryResponseDto._();

  factory CreatePaperHistoryResponseDto([
    void updates(CreatePaperHistoryResponseDtoBuilder b),
  ]) = _$CreatePaperHistoryResponseDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CreatePaperHistoryResponseDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CreatePaperHistoryResponseDto> get serializer =>
      _$CreatePaperHistoryResponseDtoSerializer();
}

class _$CreatePaperHistoryResponseDtoSerializer
    implements PrimitiveSerializer<CreatePaperHistoryResponseDto> {
  @override
  final Iterable<Type> types = const [
    CreatePaperHistoryResponseDto,
    _$CreatePaperHistoryResponseDto,
  ];

  @override
  final String wireName = r'CreatePaperHistoryResponseDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CreatePaperHistoryResponseDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'entries';
    yield serializers.serialize(
      object.entries,
      specifiedType: const FullType(BuiltList, [
        FullType(PaperHistoryEntryDto),
      ]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CreatePaperHistoryResponseDto object, {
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
    required CreatePaperHistoryResponseDtoBuilder result,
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
                      FullType(PaperHistoryEntryDto),
                    ]),
                  )
                  as BuiltList<PaperHistoryEntryDto>;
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
  CreatePaperHistoryResponseDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CreatePaperHistoryResponseDtoBuilder();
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
