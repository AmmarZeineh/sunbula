//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:sunbula_api/src/model/sync_attendance_dto_records_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'sync_attendance_dto.g.dart';

/// SyncAttendanceDto
///
/// Properties:
/// * [records]
@BuiltValue()
abstract class SyncAttendanceDto
    implements Built<SyncAttendanceDto, SyncAttendanceDtoBuilder> {
  @BuiltValueField(wireName: r'records')
  BuiltList<SyncAttendanceDtoRecordsInner> get records;

  SyncAttendanceDto._();

  factory SyncAttendanceDto([void updates(SyncAttendanceDtoBuilder b)]) =
      _$SyncAttendanceDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SyncAttendanceDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SyncAttendanceDto> get serializer =>
      _$SyncAttendanceDtoSerializer();
}

class _$SyncAttendanceDtoSerializer
    implements PrimitiveSerializer<SyncAttendanceDto> {
  @override
  final Iterable<Type> types = const [SyncAttendanceDto, _$SyncAttendanceDto];

  @override
  final String wireName = r'SyncAttendanceDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SyncAttendanceDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'records';
    yield serializers.serialize(
      object.records,
      specifiedType: const FullType(BuiltList, [
        FullType(SyncAttendanceDtoRecordsInner),
      ]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SyncAttendanceDto object, {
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
    required SyncAttendanceDtoBuilder result,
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
                      FullType(SyncAttendanceDtoRecordsInner),
                    ]),
                  )
                  as BuiltList<SyncAttendanceDtoRecordsInner>;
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
  SyncAttendanceDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SyncAttendanceDtoBuilder();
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
