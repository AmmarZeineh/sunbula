//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'add_admin_dto.g.dart';

/// AddAdminDto
///
/// Properties:
/// * [phone]
/// * [fullName]
@BuiltValue()
abstract class AddAdminDto implements Built<AddAdminDto, AddAdminDtoBuilder> {
  @BuiltValueField(wireName: r'phone')
  String get phone;

  @BuiltValueField(wireName: r'fullName')
  String get fullName;

  AddAdminDto._();

  factory AddAdminDto([void updates(AddAdminDtoBuilder b)]) = _$AddAdminDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AddAdminDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AddAdminDto> get serializer => _$AddAdminDtoSerializer();
}

class _$AddAdminDtoSerializer implements PrimitiveSerializer<AddAdminDto> {
  @override
  final Iterable<Type> types = const [AddAdminDto, _$AddAdminDto];

  @override
  final String wireName = r'AddAdminDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AddAdminDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'phone';
    yield serializers.serialize(
      object.phone,
      specifiedType: const FullType(String),
    );
    yield r'fullName';
    yield serializers.serialize(
      object.fullName,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AddAdminDto object, {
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
    required AddAdminDtoBuilder result,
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
        case r'fullName':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.fullName = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AddAdminDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AddAdminDtoBuilder();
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
