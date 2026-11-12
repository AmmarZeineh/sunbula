//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'assign_manager_dto.g.dart';

/// AssignManagerDto
///
/// Properties:
/// * [managerPhone]
/// * [managerName]
@BuiltValue()
abstract class AssignManagerDto
    implements Built<AssignManagerDto, AssignManagerDtoBuilder> {
  @BuiltValueField(wireName: r'managerPhone')
  String get managerPhone;

  @BuiltValueField(wireName: r'managerName')
  String get managerName;

  AssignManagerDto._();

  factory AssignManagerDto([void updates(AssignManagerDtoBuilder b)]) =
      _$AssignManagerDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AssignManagerDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AssignManagerDto> get serializer =>
      _$AssignManagerDtoSerializer();
}

class _$AssignManagerDtoSerializer
    implements PrimitiveSerializer<AssignManagerDto> {
  @override
  final Iterable<Type> types = const [AssignManagerDto, _$AssignManagerDto];

  @override
  final String wireName = r'AssignManagerDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AssignManagerDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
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
    AssignManagerDto object, {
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
    required AssignManagerDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
  AssignManagerDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AssignManagerDtoBuilder();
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
