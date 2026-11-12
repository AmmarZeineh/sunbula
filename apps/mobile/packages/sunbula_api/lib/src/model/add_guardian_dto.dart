//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'add_guardian_dto.g.dart';

/// AddGuardianDto
///
/// Properties:
/// * [phone]
/// * [name]
@BuiltValue()
abstract class AddGuardianDto
    implements Built<AddGuardianDto, AddGuardianDtoBuilder> {
  @BuiltValueField(wireName: r'phone')
  String get phone;

  @BuiltValueField(wireName: r'name')
  String get name;

  AddGuardianDto._();

  factory AddGuardianDto([void updates(AddGuardianDtoBuilder b)]) =
      _$AddGuardianDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AddGuardianDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AddGuardianDto> get serializer =>
      _$AddGuardianDtoSerializer();
}

class _$AddGuardianDtoSerializer
    implements PrimitiveSerializer<AddGuardianDto> {
  @override
  final Iterable<Type> types = const [AddGuardianDto, _$AddGuardianDto];

  @override
  final String wireName = r'AddGuardianDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AddGuardianDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'phone';
    yield serializers.serialize(
      object.phone,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AddGuardianDto object, {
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
    required AddGuardianDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'phone':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.phone = valueDes;
          break;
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
  AddGuardianDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AddGuardianDtoBuilder();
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
