//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'create_circle_dto.g.dart';

/// CreateCircleDto
///
/// Properties:
/// * [name]
/// * [teacherPhone]
/// * [teacherName]
/// * [scheduleDays]
@BuiltValue()
abstract class CreateCircleDto
    implements Built<CreateCircleDto, CreateCircleDtoBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'teacherPhone')
  String get teacherPhone;

  @BuiltValueField(wireName: r'teacherName')
  String get teacherName;

  @BuiltValueField(wireName: r'scheduleDays')
  BuiltList<int> get scheduleDays;

  CreateCircleDto._();

  factory CreateCircleDto([void updates(CreateCircleDtoBuilder b)]) =
      _$CreateCircleDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CreateCircleDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CreateCircleDto> get serializer =>
      _$CreateCircleDtoSerializer();
}

class _$CreateCircleDtoSerializer
    implements PrimitiveSerializer<CreateCircleDto> {
  @override
  final Iterable<Type> types = const [CreateCircleDto, _$CreateCircleDto];

  @override
  final String wireName = r'CreateCircleDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CreateCircleDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'teacherPhone';
    yield serializers.serialize(
      object.teacherPhone,
      specifiedType: const FullType(String),
    );
    yield r'teacherName';
    yield serializers.serialize(
      object.teacherName,
      specifiedType: const FullType(String),
    );
    yield r'scheduleDays';
    yield serializers.serialize(
      object.scheduleDays,
      specifiedType: const FullType(BuiltList, [FullType(int)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CreateCircleDto object, {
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
    required CreateCircleDtoBuilder result,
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
        case r'teacherPhone':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.teacherPhone = valueDes;
          break;
        case r'teacherName':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.teacherName = valueDes;
          break;
        case r'scheduleDays':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [FullType(int)]),
                  )
                  as BuiltList<int>;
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
  CreateCircleDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CreateCircleDtoBuilder();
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
