//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:sunbula_api/src/model/save_attendance_response_dto_records_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'save_attendance_response_dto.g.dart';

/// SaveAttendanceResponseDto
///
/// Properties:
/// * [records]
@BuiltValue()
abstract class SaveAttendanceResponseDto
    implements
        Built<SaveAttendanceResponseDto, SaveAttendanceResponseDtoBuilder> {
  @BuiltValueField(wireName: r'records')
  BuiltList<SaveAttendanceResponseDtoRecordsInner> get records;

  SaveAttendanceResponseDto._();

  factory SaveAttendanceResponseDto([
    void updates(SaveAttendanceResponseDtoBuilder b),
  ]) = _$SaveAttendanceResponseDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SaveAttendanceResponseDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SaveAttendanceResponseDto> get serializer =>
      _$SaveAttendanceResponseDtoSerializer();
}

class _$SaveAttendanceResponseDtoSerializer
    implements PrimitiveSerializer<SaveAttendanceResponseDto> {
  @override
  final Iterable<Type> types = const [
    SaveAttendanceResponseDto,
    _$SaveAttendanceResponseDto,
  ];

  @override
  final String wireName = r'SaveAttendanceResponseDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SaveAttendanceResponseDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'records';
    yield serializers.serialize(
      object.records,
      specifiedType: const FullType(BuiltList, [
        FullType(SaveAttendanceResponseDtoRecordsInner),
      ]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SaveAttendanceResponseDto object, {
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
    required SaveAttendanceResponseDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'records':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(SaveAttendanceResponseDtoRecordsInner),
                    ]),
                  )
                  as BuiltList<SaveAttendanceResponseDtoRecordsInner>;
          result.records.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SaveAttendanceResponseDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SaveAttendanceResponseDtoBuilder();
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
