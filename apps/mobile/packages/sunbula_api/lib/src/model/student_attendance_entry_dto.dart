//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'student_attendance_entry_dto.g.dart';

/// StudentAttendanceEntryDto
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
/// * [circleId]
/// * [date]
/// * [kind]
@BuiltValue()
abstract class StudentAttendanceEntryDto
    implements
        Built<StudentAttendanceEntryDto, StudentAttendanceEntryDtoBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'sessionId')
  String get sessionId;

  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  @BuiltValueField(wireName: r'mosqueId')
  String get mosqueId;

  @BuiltValueField(wireName: r'status')
  StudentAttendanceEntryDtoStatusEnum get status;
  // enum statusEnum {  PRESENT,  ABSENT,  LATE,  EXCUSED,  };

  @BuiltValueField(wireName: r'recordedBy')
  String get recordedBy;

  @BuiltValueField(wireName: r'recordedAt')
  String get recordedAt;

  @BuiltValueField(wireName: r'updatedAt')
  String get updatedAt;

  @BuiltValueField(wireName: r'circleId')
  String get circleId;

  @BuiltValueField(wireName: r'date')
  String get date;

  @BuiltValueField(wireName: r'kind')
  StudentAttendanceEntryDtoKindEnum get kind;
  // enum kindEnum {  SCHEDULED,  EXTRA,  };

  StudentAttendanceEntryDto._();

  factory StudentAttendanceEntryDto([
    void updates(StudentAttendanceEntryDtoBuilder b),
  ]) = _$StudentAttendanceEntryDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StudentAttendanceEntryDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StudentAttendanceEntryDto> get serializer =>
      _$StudentAttendanceEntryDtoSerializer();
}

class _$StudentAttendanceEntryDtoSerializer
    implements PrimitiveSerializer<StudentAttendanceEntryDto> {
  @override
  final Iterable<Type> types = const [
    StudentAttendanceEntryDto,
    _$StudentAttendanceEntryDto,
  ];

  @override
  final String wireName = r'StudentAttendanceEntryDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StudentAttendanceEntryDto object, {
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
      specifiedType: const FullType(StudentAttendanceEntryDtoStatusEnum),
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
    yield r'circleId';
    yield serializers.serialize(
      object.circleId,
      specifiedType: const FullType(String),
    );
    yield r'date';
    yield serializers.serialize(
      object.date,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(StudentAttendanceEntryDtoKindEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StudentAttendanceEntryDto object, {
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
    required StudentAttendanceEntryDtoBuilder result,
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
                      StudentAttendanceEntryDtoStatusEnum,
                    ),
                  )
                  as StudentAttendanceEntryDtoStatusEnum;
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
        case r'circleId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.circleId = valueDes;
          break;
        case r'date':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.date = valueDes;
          break;
        case r'kind':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(
                      StudentAttendanceEntryDtoKindEnum,
                    ),
                  )
                  as StudentAttendanceEntryDtoKindEnum;
          result.kind = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StudentAttendanceEntryDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StudentAttendanceEntryDtoBuilder();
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

class StudentAttendanceEntryDtoStatusEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'PRESENT')
  static const StudentAttendanceEntryDtoStatusEnum PRESENT =
      _$studentAttendanceEntryDtoStatusEnum_PRESENT;
  @BuiltValueEnumConst(wireName: r'ABSENT')
  static const StudentAttendanceEntryDtoStatusEnum ABSENT =
      _$studentAttendanceEntryDtoStatusEnum_ABSENT;
  @BuiltValueEnumConst(wireName: r'LATE')
  static const StudentAttendanceEntryDtoStatusEnum LATE =
      _$studentAttendanceEntryDtoStatusEnum_LATE;
  @BuiltValueEnumConst(wireName: r'EXCUSED')
  static const StudentAttendanceEntryDtoStatusEnum EXCUSED =
      _$studentAttendanceEntryDtoStatusEnum_EXCUSED;

  static Serializer<StudentAttendanceEntryDtoStatusEnum> get serializer =>
      _$studentAttendanceEntryDtoStatusEnumSerializer;

  const StudentAttendanceEntryDtoStatusEnum._(String name) : super(name);

  static BuiltSet<StudentAttendanceEntryDtoStatusEnum> get values =>
      _$studentAttendanceEntryDtoStatusEnumValues;
  static StudentAttendanceEntryDtoStatusEnum valueOf(String name) =>
      _$studentAttendanceEntryDtoStatusEnumValueOf(name);
}

class StudentAttendanceEntryDtoKindEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'SCHEDULED')
  static const StudentAttendanceEntryDtoKindEnum SCHEDULED =
      _$studentAttendanceEntryDtoKindEnum_SCHEDULED;
  @BuiltValueEnumConst(wireName: r'EXTRA')
  static const StudentAttendanceEntryDtoKindEnum EXTRA =
      _$studentAttendanceEntryDtoKindEnum_EXTRA;

  static Serializer<StudentAttendanceEntryDtoKindEnum> get serializer =>
      _$studentAttendanceEntryDtoKindEnumSerializer;

  const StudentAttendanceEntryDtoKindEnum._(String name) : super(name);

  static BuiltSet<StudentAttendanceEntryDtoKindEnum> get values =>
      _$studentAttendanceEntryDtoKindEnumValues;
  static StudentAttendanceEntryDtoKindEnum valueOf(String name) =>
      _$studentAttendanceEntryDtoKindEnumValueOf(name);
}
