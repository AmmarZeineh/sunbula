//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'save_attendance_dto_records_inner.g.dart';

/// SaveAttendanceDtoRecordsInner
///
/// Properties:
/// * [studentId]
/// * [status]
@BuiltValue()
abstract class SaveAttendanceDtoRecordsInner
    implements
        Built<
          SaveAttendanceDtoRecordsInner,
          SaveAttendanceDtoRecordsInnerBuilder
        > {
  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  @BuiltValueField(wireName: r'status')
  SaveAttendanceDtoRecordsInnerStatusEnum get status;
  // enum statusEnum {  PRESENT,  ABSENT,  LATE,  EXCUSED,  };

  SaveAttendanceDtoRecordsInner._();

  factory SaveAttendanceDtoRecordsInner([
    void updates(SaveAttendanceDtoRecordsInnerBuilder b),
  ]) = _$SaveAttendanceDtoRecordsInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SaveAttendanceDtoRecordsInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SaveAttendanceDtoRecordsInner> get serializer =>
      _$SaveAttendanceDtoRecordsInnerSerializer();
}

class _$SaveAttendanceDtoRecordsInnerSerializer
    implements PrimitiveSerializer<SaveAttendanceDtoRecordsInner> {
  @override
  final Iterable<Type> types = const [
    SaveAttendanceDtoRecordsInner,
    _$SaveAttendanceDtoRecordsInner,
  ];

  @override
  final String wireName = r'SaveAttendanceDtoRecordsInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SaveAttendanceDtoRecordsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'studentId';
    yield serializers.serialize(
      object.studentId,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(SaveAttendanceDtoRecordsInnerStatusEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SaveAttendanceDtoRecordsInner object, {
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
    required SaveAttendanceDtoRecordsInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
                      SaveAttendanceDtoRecordsInnerStatusEnum,
                    ),
                  )
                  as SaveAttendanceDtoRecordsInnerStatusEnum;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SaveAttendanceDtoRecordsInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SaveAttendanceDtoRecordsInnerBuilder();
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

class SaveAttendanceDtoRecordsInnerStatusEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'PRESENT')
  static const SaveAttendanceDtoRecordsInnerStatusEnum PRESENT =
      _$saveAttendanceDtoRecordsInnerStatusEnum_PRESENT;
  @BuiltValueEnumConst(wireName: r'ABSENT')
  static const SaveAttendanceDtoRecordsInnerStatusEnum ABSENT =
      _$saveAttendanceDtoRecordsInnerStatusEnum_ABSENT;
  @BuiltValueEnumConst(wireName: r'LATE')
  static const SaveAttendanceDtoRecordsInnerStatusEnum LATE =
      _$saveAttendanceDtoRecordsInnerStatusEnum_LATE;
  @BuiltValueEnumConst(wireName: r'EXCUSED')
  static const SaveAttendanceDtoRecordsInnerStatusEnum EXCUSED =
      _$saveAttendanceDtoRecordsInnerStatusEnum_EXCUSED;

  static Serializer<SaveAttendanceDtoRecordsInnerStatusEnum> get serializer =>
      _$saveAttendanceDtoRecordsInnerStatusEnumSerializer;

  const SaveAttendanceDtoRecordsInnerStatusEnum._(String name) : super(name);

  static BuiltSet<SaveAttendanceDtoRecordsInnerStatusEnum> get values =>
      _$saveAttendanceDtoRecordsInnerStatusEnumValues;
  static SaveAttendanceDtoRecordsInnerStatusEnum valueOf(String name) =>
      _$saveAttendanceDtoRecordsInnerStatusEnumValueOf(name);
}
