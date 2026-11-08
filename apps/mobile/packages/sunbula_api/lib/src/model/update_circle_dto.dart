//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'update_circle_dto.g.dart';

/// UpdateCircleDto
///
/// Properties:
/// * [name]
/// * [scheduleDays]
@BuiltValue()
abstract class UpdateCircleDto
    implements Built<UpdateCircleDto, UpdateCircleDtoBuilder> {
  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'scheduleDays')
  BuiltList<int>? get scheduleDays;

  UpdateCircleDto._();

  factory UpdateCircleDto([void updates(UpdateCircleDtoBuilder b)]) =
      _$UpdateCircleDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UpdateCircleDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UpdateCircleDto> get serializer =>
      _$UpdateCircleDtoSerializer();
}

class _$UpdateCircleDtoSerializer
    implements PrimitiveSerializer<UpdateCircleDto> {
  @override
  final Iterable<Type> types = const [UpdateCircleDto, _$UpdateCircleDto];

  @override
  final String wireName = r'UpdateCircleDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UpdateCircleDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.name != null) {
      yield r'name';
      yield serializers.serialize(
        object.name,
        specifiedType: const FullType(String),
      );
    }
    if (object.scheduleDays != null) {
      yield r'scheduleDays';
      yield serializers.serialize(
        object.scheduleDays,
        specifiedType: const FullType(BuiltList, [FullType(int)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    UpdateCircleDto object, {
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
    required UpdateCircleDtoBuilder result,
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
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.name = valueDes;
          break;
        case r'scheduleDays':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(BuiltList, [
                      FullType(int),
                    ]),
                  )
                  as BuiltList<int>?;
          if (valueDes == null) continue;
          result.scheduleDays.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UpdateCircleDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UpdateCircleDtoBuilder();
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
