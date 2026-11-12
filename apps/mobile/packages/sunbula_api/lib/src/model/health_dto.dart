//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'health_dto.g.dart';

/// HealthDto
///
/// Properties:
/// * [status]
@BuiltValue()
abstract class HealthDto implements Built<HealthDto, HealthDtoBuilder> {
  @BuiltValueField(wireName: r'status')
  HealthDtoStatusEnum get status;
  // enum statusEnum {  ok,  };

  HealthDto._();

  factory HealthDto([void updates(HealthDtoBuilder b)]) = _$HealthDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(HealthDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<HealthDto> get serializer => _$HealthDtoSerializer();
}

class _$HealthDtoSerializer implements PrimitiveSerializer<HealthDto> {
  @override
  final Iterable<Type> types = const [HealthDto, _$HealthDto];

  @override
  final String wireName = r'HealthDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    HealthDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(HealthDtoStatusEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    HealthDto object, {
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
    required HealthDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'status':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(HealthDtoStatusEnum),
                  )
                  as HealthDtoStatusEnum;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  HealthDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = HealthDtoBuilder();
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

class HealthDtoStatusEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'ok')
  static const HealthDtoStatusEnum ok = _$healthDtoStatusEnum_ok;

  static Serializer<HealthDtoStatusEnum> get serializer =>
      _$healthDtoStatusEnumSerializer;

  const HealthDtoStatusEnum._(String name) : super(name);

  static BuiltSet<HealthDtoStatusEnum> get values =>
      _$healthDtoStatusEnumValues;
  static HealthDtoStatusEnum valueOf(String name) =>
      _$healthDtoStatusEnumValueOf(name);
}
