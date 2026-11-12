//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'rename_mosque_dto.g.dart';

/// RenameMosqueDto
///
/// Properties:
/// * [name]
@BuiltValue()
abstract class RenameMosqueDto
    implements Built<RenameMosqueDto, RenameMosqueDtoBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  RenameMosqueDto._();

  factory RenameMosqueDto([void updates(RenameMosqueDtoBuilder b)]) =
      _$RenameMosqueDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RenameMosqueDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RenameMosqueDto> get serializer =>
      _$RenameMosqueDtoSerializer();
}

class _$RenameMosqueDtoSerializer
    implements PrimitiveSerializer<RenameMosqueDto> {
  @override
  final Iterable<Type> types = const [RenameMosqueDto, _$RenameMosqueDto];

  @override
  final String wireName = r'RenameMosqueDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RenameMosqueDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RenameMosqueDto object, {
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
    required RenameMosqueDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.name = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RenameMosqueDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RenameMosqueDtoBuilder();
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
