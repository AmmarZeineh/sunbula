//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sunbula_api/src/model/created_student_response_dto_invites_inner.dart';
import 'package:built_collection/built_collection.dart';
import 'package:sunbula_api/src/model/student_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'created_student_response_dto.g.dart';

/// CreatedStudentResponseDto
///
/// Properties:
/// * [replayed]
/// * [student]
/// * [invites]
@BuiltValue()
abstract class CreatedStudentResponseDto
    implements
        Built<CreatedStudentResponseDto, CreatedStudentResponseDtoBuilder> {
  @BuiltValueField(wireName: r'replayed')
  bool get replayed;

  @BuiltValueField(wireName: r'student')
  StudentDto get student;

  @BuiltValueField(wireName: r'invites')
  BuiltList<CreatedStudentResponseDtoInvitesInner> get invites;

  CreatedStudentResponseDto._();

  factory CreatedStudentResponseDto([
    void updates(CreatedStudentResponseDtoBuilder b),
  ]) = _$CreatedStudentResponseDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CreatedStudentResponseDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CreatedStudentResponseDto> get serializer =>
      _$CreatedStudentResponseDtoSerializer();
}

class _$CreatedStudentResponseDtoSerializer
    implements PrimitiveSerializer<CreatedStudentResponseDto> {
  @override
  final Iterable<Type> types = const [
    CreatedStudentResponseDto,
    _$CreatedStudentResponseDto,
  ];

  @override
  final String wireName = r'CreatedStudentResponseDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CreatedStudentResponseDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'replayed';
    yield serializers.serialize(
      object.replayed,
      specifiedType: const FullType(bool),
    );
    yield r'student';
    yield serializers.serialize(
      object.student,
      specifiedType: const FullType(StudentDto),
    );
    yield r'invites';
    yield serializers.serialize(
      object.invites,
      specifiedType: const FullType(BuiltList, [
        FullType(CreatedStudentResponseDtoInvitesInner),
      ]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CreatedStudentResponseDto object, {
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
    required CreatedStudentResponseDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'replayed':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(bool),
                  )
                  as bool;
          result.replayed = valueDes;
          break;
        case r'student':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(StudentDto),
                  )
                  as StudentDto;
          result.student.replace(valueDes);
          break;
        case r'invites':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(CreatedStudentResponseDtoInvitesInner),
                    ]),
                  )
                  as BuiltList<CreatedStudentResponseDtoInvitesInner>;
          result.invites.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CreatedStudentResponseDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CreatedStudentResponseDtoBuilder();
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
