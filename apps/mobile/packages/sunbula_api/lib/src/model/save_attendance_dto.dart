//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:sunbula_api/src/model/save_attendance_dto_records_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'save_attendance_dto.g.dart';

/// SaveAttendanceDto
///
/// Properties:
/// * [records]
@BuiltValue()
abstract class SaveAttendanceDto
    implements Built<SaveAttendanceDto, SaveAttendanceDtoBuilder> {
  @BuiltValueField(wireName: r'records')
  BuiltList<SaveAttendanceDtoRecordsInner> get records;

  SaveAttendanceDto._();

  factory SaveAttendanceDto([void updates(SaveAttendanceDtoBuilder b)]) =
      _$SaveAttendanceDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SaveAttendanceDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SaveAttendanceDto> get serializer =>
      _$SaveAttendanceDtoSerializer();
}

class _$SaveAttendanceDtoSerializer
    implements PrimitiveSerializer<SaveAttendanceDto> {
  @override
  final Iterable<Type> types = const [SaveAttendanceDto, _$SaveAttendanceDto];

  @override
  final String wireName = r'SaveAttendanceDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SaveAttendanceDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'records';
    yield serializers.serialize(
      object.records,
      specifiedType: const FullType(BuiltList, [
        FullType(SaveAttendanceDtoRecordsInner),
      ]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SaveAttendanceDto object, {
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
    required SaveAttendanceDtoBuilder result,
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
                      FullType(SaveAttendanceDtoRecordsInner),
                    ]),
                  )
                  as BuiltList<SaveAttendanceDtoRecordsInner>;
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
  SaveAttendanceDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SaveAttendanceDtoBuilder();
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
