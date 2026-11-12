//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sunbula_api/src/model/admin_dto.dart';
import 'package:sunbula_api/src/model/issued_invite_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'add_admin_response_dto.g.dart';

/// AddAdminResponseDto
///
/// Properties:
/// * [admin]
/// * [invite]
@BuiltValue()
abstract class AddAdminResponseDto
    implements Built<AddAdminResponseDto, AddAdminResponseDtoBuilder> {
  @BuiltValueField(wireName: r'admin')
  AdminDto get admin;

  @BuiltValueField(wireName: r'invite')
  IssuedInviteDto? get invite;

  AddAdminResponseDto._();

  factory AddAdminResponseDto([void updates(AddAdminResponseDtoBuilder b)]) =
      _$AddAdminResponseDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AddAdminResponseDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AddAdminResponseDto> get serializer =>
      _$AddAdminResponseDtoSerializer();
}

class _$AddAdminResponseDtoSerializer
    implements PrimitiveSerializer<AddAdminResponseDto> {
  @override
  final Iterable<Type> types = const [
    AddAdminResponseDto,
    _$AddAdminResponseDto,
  ];

  @override
  final String wireName = r'AddAdminResponseDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AddAdminResponseDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'admin';
    yield serializers.serialize(
      object.admin,
      specifiedType: const FullType(AdminDto),
    );
    if (object.invite != null) {
      yield r'invite';
      yield serializers.serialize(
        object.invite,
        specifiedType: const FullType(IssuedInviteDto),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AddAdminResponseDto object, {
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
    required AddAdminResponseDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'admin':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(AdminDto),
                  )
                  as AdminDto;
          result.admin.replace(valueDes);
          break;
        case r'invite':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(IssuedInviteDto),
                  )
                  as IssuedInviteDto?;
          if (valueDes == null) continue;
          result.invite.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AddAdminResponseDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AddAdminResponseDtoBuilder();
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
