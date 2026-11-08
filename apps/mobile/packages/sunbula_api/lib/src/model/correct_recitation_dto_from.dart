//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'correct_recitation_dto_from.g.dart';

/// CorrectRecitationDtoFrom
///
/// Properties:
/// * [surah]
/// * [ayah]
@BuiltValue()
abstract class CorrectRecitationDtoFrom
    implements
        Built<CorrectRecitationDtoFrom, CorrectRecitationDtoFromBuilder> {
  @BuiltValueField(wireName: r'surah')
  int get surah;

  @BuiltValueField(wireName: r'ayah')
  int get ayah;

  CorrectRecitationDtoFrom._();

  factory CorrectRecitationDtoFrom([
    void updates(CorrectRecitationDtoFromBuilder b),
  ]) = _$CorrectRecitationDtoFrom;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CorrectRecitationDtoFromBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CorrectRecitationDtoFrom> get serializer =>
      _$CorrectRecitationDtoFromSerializer();
}

class _$CorrectRecitationDtoFromSerializer
    implements PrimitiveSerializer<CorrectRecitationDtoFrom> {
  @override
  final Iterable<Type> types = const [
    CorrectRecitationDtoFrom,
    _$CorrectRecitationDtoFrom,
  ];

  @override
  final String wireName = r'CorrectRecitationDtoFrom';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CorrectRecitationDtoFrom object, {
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
  }

  @override
  Object serialize(
    Serializers serializers,
    CorrectRecitationDtoFrom object, {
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
    required CorrectRecitationDtoFromBuilder result,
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CorrectRecitationDtoFrom deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CorrectRecitationDtoFromBuilder();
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
