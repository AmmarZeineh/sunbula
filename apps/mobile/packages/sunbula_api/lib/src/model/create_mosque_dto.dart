//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'create_mosque_dto.g.dart';

/// CreateMosqueDto
///
/// Properties:
/// * [name]
/// * [managerPhone]
/// * [managerName]
@BuiltValue()
abstract class CreateMosqueDto
    implements Built<CreateMosqueDto, CreateMosqueDtoBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'managerPhone')
  String get managerPhone;

  @BuiltValueField(wireName: r'managerName')
  String get managerName;

  CreateMosqueDto._();

  factory CreateMosqueDto([void updates(CreateMosqueDtoBuilder b)]) =
      _$CreateMosqueDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CreateMosqueDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CreateMosqueDto> get serializer =>
      _$CreateMosqueDtoSerializer();
}

class _$CreateMosqueDtoSerializer
    implements PrimitiveSerializer<CreateMosqueDto> {
  @override
  final Iterable<Type> types = const [CreateMosqueDto, _$CreateMosqueDto];

  @override
  final String wireName = r'CreateMosqueDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CreateMosqueDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'managerPhone';
    yield serializers.serialize(
      object.managerPhone,
      specifiedType: const FullType(String),
    );
    yield r'managerName';
    yield serializers.serialize(
      object.managerName,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CreateMosqueDto object, {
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
    required CreateMosqueDtoBuilder result,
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
        case r'managerPhone':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.managerPhone = valueDes;
          break;
        case r'managerName':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.managerName = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CreateMosqueDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CreateMosqueDtoBuilder();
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
