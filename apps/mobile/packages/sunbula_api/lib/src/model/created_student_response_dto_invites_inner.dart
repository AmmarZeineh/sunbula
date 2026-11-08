//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sunbula_api/src/model/issued_invite_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'created_student_response_dto_invites_inner.g.dart';

/// CreatedStudentResponseDtoInvitesInner
///
/// Properties:
/// * [phone]
/// * [invite]
/// * [inviteWithheld]
@BuiltValue()
abstract class CreatedStudentResponseDtoInvitesInner
    implements
        Built<
          CreatedStudentResponseDtoInvitesInner,
          CreatedStudentResponseDtoInvitesInnerBuilder
        > {
  @BuiltValueField(wireName: r'phone')
  String get phone;

  @BuiltValueField(wireName: r'invite')
  IssuedInviteDto? get invite;

  @BuiltValueField(wireName: r'inviteWithheld')
  bool? get inviteWithheld;

  CreatedStudentResponseDtoInvitesInner._();

  factory CreatedStudentResponseDtoInvitesInner([
    void updates(CreatedStudentResponseDtoInvitesInnerBuilder b),
  ]) = _$CreatedStudentResponseDtoInvitesInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CreatedStudentResponseDtoInvitesInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CreatedStudentResponseDtoInvitesInner> get serializer =>
      _$CreatedStudentResponseDtoInvitesInnerSerializer();
}

class _$CreatedStudentResponseDtoInvitesInnerSerializer
    implements PrimitiveSerializer<CreatedStudentResponseDtoInvitesInner> {
  @override
  final Iterable<Type> types = const [
    CreatedStudentResponseDtoInvitesInner,
    _$CreatedStudentResponseDtoInvitesInner,
  ];

  @override
  final String wireName = r'CreatedStudentResponseDtoInvitesInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CreatedStudentResponseDtoInvitesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'phone';
    yield serializers.serialize(
      object.phone,
      specifiedType: const FullType(String),
    );
    if (object.invite != null) {
      yield r'invite';
      yield serializers.serialize(
        object.invite,
        specifiedType: const FullType(IssuedInviteDto),
      );
    }
    if (object.inviteWithheld != null) {
      yield r'inviteWithheld';
      yield serializers.serialize(
        object.inviteWithheld,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CreatedStudentResponseDtoInvitesInner object, {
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
    required CreatedStudentResponseDtoInvitesInnerBuilder result,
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
        case r'inviteWithheld':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(bool),
                  )
                  as bool?;
          if (valueDes == null) continue;
          result.inviteWithheld = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CreatedStudentResponseDtoInvitesInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CreatedStudentResponseDtoInvitesInnerBuilder();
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
