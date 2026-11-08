//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'sync_attendance_dto_records_inner.g.dart';

/// SyncAttendanceDtoRecordsInner
///
/// Properties:
/// * [clientRecordId]
/// * [studentId]
/// * [status]
/// * [recordedAt]
@BuiltValue()
abstract class SyncAttendanceDtoRecordsInner
    implements
        Built<
          SyncAttendanceDtoRecordsInner,
          SyncAttendanceDtoRecordsInnerBuilder
        > {
  @BuiltValueField(wireName: r'clientRecordId')
  String get clientRecordId;

  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  @BuiltValueField(wireName: r'status')
  SyncAttendanceDtoRecordsInnerStatusEnum get status;
  // enum statusEnum {  PRESENT,  ABSENT,  LATE,  EXCUSED,  };

  @BuiltValueField(wireName: r'recordedAt')
  DateTime get recordedAt;

  SyncAttendanceDtoRecordsInner._();

  factory SyncAttendanceDtoRecordsInner([
    void updates(SyncAttendanceDtoRecordsInnerBuilder b),
  ]) = _$SyncAttendanceDtoRecordsInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SyncAttendanceDtoRecordsInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SyncAttendanceDtoRecordsInner> get serializer =>
      _$SyncAttendanceDtoRecordsInnerSerializer();
}

class _$SyncAttendanceDtoRecordsInnerSerializer
    implements PrimitiveSerializer<SyncAttendanceDtoRecordsInner> {
  @override
  final Iterable<Type> types = const [
    SyncAttendanceDtoRecordsInner,
    _$SyncAttendanceDtoRecordsInner,
  ];

  @override
  final String wireName = r'SyncAttendanceDtoRecordsInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SyncAttendanceDtoRecordsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'clientRecordId';
    yield serializers.serialize(
      object.clientRecordId,
      specifiedType: const FullType(String),
    );
    yield r'studentId';
    yield serializers.serialize(
      object.studentId,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(SyncAttendanceDtoRecordsInnerStatusEnum),
    );
    yield r'recordedAt';
    yield serializers.serialize(
      object.recordedAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SyncAttendanceDtoRecordsInner object, {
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
    required SyncAttendanceDtoRecordsInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'clientRecordId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.clientRecordId = valueDes;
          break;
        case r'studentId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.studentId = valueDes;
          break;
        case r'status':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(
                      SyncAttendanceDtoRecordsInnerStatusEnum,
                    ),
                  )
                  as SyncAttendanceDtoRecordsInnerStatusEnum;
          result.status = valueDes;
          break;
        case r'recordedAt':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(DateTime),
                  )
                  as DateTime;
          result.recordedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SyncAttendanceDtoRecordsInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SyncAttendanceDtoRecordsInnerBuilder();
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

class SyncAttendanceDtoRecordsInnerStatusEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'PRESENT')
  static const SyncAttendanceDtoRecordsInnerStatusEnum PRESENT =
      _$syncAttendanceDtoRecordsInnerStatusEnum_PRESENT;
  @BuiltValueEnumConst(wireName: r'ABSENT')
  static const SyncAttendanceDtoRecordsInnerStatusEnum ABSENT =
      _$syncAttendanceDtoRecordsInnerStatusEnum_ABSENT;
  @BuiltValueEnumConst(wireName: r'LATE')
  static const SyncAttendanceDtoRecordsInnerStatusEnum LATE =
      _$syncAttendanceDtoRecordsInnerStatusEnum_LATE;
  @BuiltValueEnumConst(wireName: r'EXCUSED')
  static const SyncAttendanceDtoRecordsInnerStatusEnum EXCUSED =
      _$syncAttendanceDtoRecordsInnerStatusEnum_EXCUSED;

  static Serializer<SyncAttendanceDtoRecordsInnerStatusEnum> get serializer =>
      _$syncAttendanceDtoRecordsInnerStatusEnumSerializer;

  const SyncAttendanceDtoRecordsInnerStatusEnum._(String name) : super(name);

  static BuiltSet<SyncAttendanceDtoRecordsInnerStatusEnum> get values =>
      _$syncAttendanceDtoRecordsInnerStatusEnumValues;
  static SyncAttendanceDtoRecordsInnerStatusEnum valueOf(String name) =>
      _$syncAttendanceDtoRecordsInnerStatusEnumValueOf(name);
}
