//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'save_attendance_response_dto_records_inner.g.dart';

/// SaveAttendanceResponseDtoRecordsInner
///
/// Properties:
/// * [id]
/// * [sessionId]
/// * [studentId]
/// * [mosqueId]
/// * [status]
/// * [recordedBy]
/// * [recordedAt]
/// * [updatedAt]
@BuiltValue()
abstract class SaveAttendanceResponseDtoRecordsInner
    implements
        Built<
          SaveAttendanceResponseDtoRecordsInner,
          SaveAttendanceResponseDtoRecordsInnerBuilder
        > {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'sessionId')
  String get sessionId;

  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  @BuiltValueField(wireName: r'mosqueId')
  String get mosqueId;

  @BuiltValueField(wireName: r'status')
  SaveAttendanceResponseDtoRecordsInnerStatusEnum get status;
  // enum statusEnum {  PRESENT,  ABSENT,  LATE,  EXCUSED,  };

  @BuiltValueField(wireName: r'recordedBy')
  String get recordedBy;

  @BuiltValueField(wireName: r'recordedAt')
  String get recordedAt;

  @BuiltValueField(wireName: r'updatedAt')
  String get updatedAt;

  SaveAttendanceResponseDtoRecordsInner._();

  factory SaveAttendanceResponseDtoRecordsInner([
    void updates(SaveAttendanceResponseDtoRecordsInnerBuilder b),
  ]) = _$SaveAttendanceResponseDtoRecordsInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SaveAttendanceResponseDtoRecordsInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SaveAttendanceResponseDtoRecordsInner> get serializer =>
      _$SaveAttendanceResponseDtoRecordsInnerSerializer();
}

class _$SaveAttendanceResponseDtoRecordsInnerSerializer
    implements PrimitiveSerializer<SaveAttendanceResponseDtoRecordsInner> {
  @override
  final Iterable<Type> types = const [
    SaveAttendanceResponseDtoRecordsInner,
    _$SaveAttendanceResponseDtoRecordsInner,
  ];

  @override
  final String wireName = r'SaveAttendanceResponseDtoRecordsInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SaveAttendanceResponseDtoRecordsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'sessionId';
    yield serializers.serialize(
      object.sessionId,
      specifiedType: const FullType(String),
    );
    yield r'studentId';
    yield serializers.serialize(
      object.studentId,
      specifiedType: const FullType(String),
    );
    yield r'mosqueId';
    yield serializers.serialize(
      object.mosqueId,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(
        SaveAttendanceResponseDtoRecordsInnerStatusEnum,
      ),
    );
    yield r'recordedBy';
    yield serializers.serialize(
      object.recordedBy,
      specifiedType: const FullType(String),
    );
    yield r'recordedAt';
    yield serializers.serialize(
      object.recordedAt,
      specifiedType: const FullType(String),
    );
    yield r'updatedAt';
    yield serializers.serialize(
      object.updatedAt,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SaveAttendanceResponseDtoRecordsInner object, {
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
    required SaveAttendanceResponseDtoRecordsInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.id = valueDes;
          break;
        case r'sessionId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.sessionId = valueDes;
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
        case r'mosqueId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.mosqueId = valueDes;
          break;
        case r'status':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(
                      SaveAttendanceResponseDtoRecordsInnerStatusEnum,
                    ),
                  )
                  as SaveAttendanceResponseDtoRecordsInnerStatusEnum;
          result.status = valueDes;
          break;
        case r'recordedBy':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.recordedBy = valueDes;
          break;
        case r'recordedAt':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.recordedAt = valueDes;
          break;
        case r'updatedAt':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.updatedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SaveAttendanceResponseDtoRecordsInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SaveAttendanceResponseDtoRecordsInnerBuilder();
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

class SaveAttendanceResponseDtoRecordsInnerStatusEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'PRESENT')
  static const SaveAttendanceResponseDtoRecordsInnerStatusEnum PRESENT =
      _$saveAttendanceResponseDtoRecordsInnerStatusEnum_PRESENT;
  @BuiltValueEnumConst(wireName: r'ABSENT')
  static const SaveAttendanceResponseDtoRecordsInnerStatusEnum ABSENT =
      _$saveAttendanceResponseDtoRecordsInnerStatusEnum_ABSENT;
  @BuiltValueEnumConst(wireName: r'LATE')
  static const SaveAttendanceResponseDtoRecordsInnerStatusEnum LATE =
      _$saveAttendanceResponseDtoRecordsInnerStatusEnum_LATE;
  @BuiltValueEnumConst(wireName: r'EXCUSED')
  static const SaveAttendanceResponseDtoRecordsInnerStatusEnum EXCUSED =
      _$saveAttendanceResponseDtoRecordsInnerStatusEnum_EXCUSED;

  static Serializer<SaveAttendanceResponseDtoRecordsInnerStatusEnum>
  get serializer => _$saveAttendanceResponseDtoRecordsInnerStatusEnumSerializer;

  const SaveAttendanceResponseDtoRecordsInnerStatusEnum._(String name)
    : super(name);

  static BuiltSet<SaveAttendanceResponseDtoRecordsInnerStatusEnum> get values =>
      _$saveAttendanceResponseDtoRecordsInnerStatusEnumValues;
  static SaveAttendanceResponseDtoRecordsInnerStatusEnum valueOf(String name) =>
      _$saveAttendanceResponseDtoRecordsInnerStatusEnumValueOf(name);
}
