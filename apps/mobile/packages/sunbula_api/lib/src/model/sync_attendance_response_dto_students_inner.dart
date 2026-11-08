//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'sync_attendance_response_dto_students_inner.g.dart';

/// SyncAttendanceResponseDtoStudentsInner
///
/// Properties:
/// * [id]
/// * [fullName]
/// * [status]
@BuiltValue()
abstract class SyncAttendanceResponseDtoStudentsInner
    implements
        Built<
          SyncAttendanceResponseDtoStudentsInner,
          SyncAttendanceResponseDtoStudentsInnerBuilder
        > {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'fullName')
  String get fullName;

  @BuiltValueField(wireName: r'status')
  SyncAttendanceResponseDtoStudentsInnerStatusEnum? get status;
  // enum statusEnum {  PRESENT,  ABSENT,  LATE,  EXCUSED,  };

  SyncAttendanceResponseDtoStudentsInner._();

  factory SyncAttendanceResponseDtoStudentsInner([
    void updates(SyncAttendanceResponseDtoStudentsInnerBuilder b),
  ]) = _$SyncAttendanceResponseDtoStudentsInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SyncAttendanceResponseDtoStudentsInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SyncAttendanceResponseDtoStudentsInner> get serializer =>
      _$SyncAttendanceResponseDtoStudentsInnerSerializer();
}

class _$SyncAttendanceResponseDtoStudentsInnerSerializer
    implements PrimitiveSerializer<SyncAttendanceResponseDtoStudentsInner> {
  @override
  final Iterable<Type> types = const [
    SyncAttendanceResponseDtoStudentsInner,
    _$SyncAttendanceResponseDtoStudentsInner,
  ];

  @override
  final String wireName = r'SyncAttendanceResponseDtoStudentsInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SyncAttendanceResponseDtoStudentsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'fullName';
    yield serializers.serialize(
      object.fullName,
      specifiedType: const FullType(String),
    );
    if (object.status != null) {
      yield r'status';
      yield serializers.serialize(
        object.status,
        specifiedType: const FullType(
          SyncAttendanceResponseDtoStudentsInnerStatusEnum,
        ),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SyncAttendanceResponseDtoStudentsInner object, {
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
    required SyncAttendanceResponseDtoStudentsInnerBuilder result,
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
        case r'fullName':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.fullName = valueDes;
          break;
        case r'status':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(
                      SyncAttendanceResponseDtoStudentsInnerStatusEnum,
                    ),
                  )
                  as SyncAttendanceResponseDtoStudentsInnerStatusEnum?;
          if (valueDes == null) continue;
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
  SyncAttendanceResponseDtoStudentsInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SyncAttendanceResponseDtoStudentsInnerBuilder();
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

class SyncAttendanceResponseDtoStudentsInnerStatusEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'PRESENT')
  static const SyncAttendanceResponseDtoStudentsInnerStatusEnum PRESENT =
      _$syncAttendanceResponseDtoStudentsInnerStatusEnum_PRESENT;
  @BuiltValueEnumConst(wireName: r'ABSENT')
  static const SyncAttendanceResponseDtoStudentsInnerStatusEnum ABSENT =
      _$syncAttendanceResponseDtoStudentsInnerStatusEnum_ABSENT;
  @BuiltValueEnumConst(wireName: r'LATE')
  static const SyncAttendanceResponseDtoStudentsInnerStatusEnum LATE =
      _$syncAttendanceResponseDtoStudentsInnerStatusEnum_LATE;
  @BuiltValueEnumConst(wireName: r'EXCUSED')
  static const SyncAttendanceResponseDtoStudentsInnerStatusEnum EXCUSED =
      _$syncAttendanceResponseDtoStudentsInnerStatusEnum_EXCUSED;

  static Serializer<SyncAttendanceResponseDtoStudentsInnerStatusEnum>
  get serializer =>
      _$syncAttendanceResponseDtoStudentsInnerStatusEnumSerializer;

  const SyncAttendanceResponseDtoStudentsInnerStatusEnum._(String name)
    : super(name);

  static BuiltSet<SyncAttendanceResponseDtoStudentsInnerStatusEnum>
  get values => _$syncAttendanceResponseDtoStudentsInnerStatusEnumValues;
  static SyncAttendanceResponseDtoStudentsInnerStatusEnum valueOf(
    String name,
  ) => _$syncAttendanceResponseDtoStudentsInnerStatusEnumValueOf(name);
}
