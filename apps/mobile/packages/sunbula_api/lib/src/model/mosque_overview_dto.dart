//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:sunbula_api/src/model/mosque_overview_dto_circles_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mosque_overview_dto.g.dart';

/// MosqueOverviewDto
///
/// Properties:
/// * [month]
/// * [circles]
@BuiltValue()
abstract class MosqueOverviewDto
    implements Built<MosqueOverviewDto, MosqueOverviewDtoBuilder> {
  @BuiltValueField(wireName: r'month')
  String get month;

  @BuiltValueField(wireName: r'circles')
  BuiltList<MosqueOverviewDtoCirclesInner> get circles;

  MosqueOverviewDto._();

  factory MosqueOverviewDto([void updates(MosqueOverviewDtoBuilder b)]) =
      _$MosqueOverviewDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MosqueOverviewDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MosqueOverviewDto> get serializer =>
      _$MosqueOverviewDtoSerializer();
}

class _$MosqueOverviewDtoSerializer
    implements PrimitiveSerializer<MosqueOverviewDto> {
  @override
  final Iterable<Type> types = const [MosqueOverviewDto, _$MosqueOverviewDto];

  @override
  final String wireName = r'MosqueOverviewDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MosqueOverviewDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'month';
    yield serializers.serialize(
      object.month,
      specifiedType: const FullType(String),
    );
    yield r'circles';
    yield serializers.serialize(
      object.circles,
      specifiedType: const FullType(BuiltList, [
        FullType(MosqueOverviewDtoCirclesInner),
      ]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MosqueOverviewDto object, {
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
    required MosqueOverviewDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'month':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.month = valueDes;
          break;
        case r'circles':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(MosqueOverviewDtoCirclesInner),
                    ]),
                  )
                  as BuiltList<MosqueOverviewDtoCirclesInner>;
          result.circles.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MosqueOverviewDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MosqueOverviewDtoBuilder();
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
