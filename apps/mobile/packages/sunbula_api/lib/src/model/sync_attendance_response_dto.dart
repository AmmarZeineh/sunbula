//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:sunbula_api/src/model/session_dto.dart';
import 'package:sunbula_api/src/model/sync_attendance_response_dto_results_inner.dart';
import 'package:sunbula_api/src/model/sync_attendance_response_dto_students_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'sync_attendance_response_dto.g.dart';

/// SyncAttendanceResponseDto
///
/// Properties:
/// * [date]
/// * [scheduled]
/// * [session]
/// * [students]
/// * [results]
@BuiltValue()
abstract class SyncAttendanceResponseDto
    implements
        Built<SyncAttendanceResponseDto, SyncAttendanceResponseDtoBuilder> {
  @BuiltValueField(wireName: r'date')
  String get date;

  @BuiltValueField(wireName: r'scheduled')
  bool get scheduled;

  @BuiltValueField(wireName: r'session')
  SessionDto? get session;

  @BuiltValueField(wireName: r'students')
  BuiltList<SyncAttendanceResponseDtoStudentsInner> get students;

  @BuiltValueField(wireName: r'results')
  BuiltList<SyncAttendanceResponseDtoResultsInner> get results;

  SyncAttendanceResponseDto._();

  factory SyncAttendanceResponseDto([
    void updates(SyncAttendanceResponseDtoBuilder b),
  ]) = _$SyncAttendanceResponseDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SyncAttendanceResponseDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SyncAttendanceResponseDto> get serializer =>
      _$SyncAttendanceResponseDtoSerializer();
}

class _$SyncAttendanceResponseDtoSerializer
    implements PrimitiveSerializer<SyncAttendanceResponseDto> {
  @override
  final Iterable<Type> types = const [
    SyncAttendanceResponseDto,
    _$SyncAttendanceResponseDto,
  ];

  @override
  final String wireName = r'SyncAttendanceResponseDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SyncAttendanceResponseDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'date';
    yield serializers.serialize(
      object.date,
      specifiedType: const FullType(String),
    );
    yield r'scheduled';
    yield serializers.serialize(
      object.scheduled,
      specifiedType: const FullType(bool),
    );
    yield r'session';
    yield object.session == null
        ? null
        : serializers.serialize(
            object.session,
            specifiedType: const FullType.nullable(SessionDto),
          );
    yield r'students';
    yield serializers.serialize(
      object.students,
      specifiedType: const FullType(BuiltList, [
        FullType(SyncAttendanceResponseDtoStudentsInner),
      ]),
    );
    yield r'results';
    yield serializers.serialize(
      object.results,
      specifiedType: const FullType(BuiltList, [
        FullType(SyncAttendanceResponseDtoResultsInner),
      ]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SyncAttendanceResponseDto object, {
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
    required SyncAttendanceResponseDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'date':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.date = valueDes;
          break;
        case r'scheduled':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(bool),
                  )
                  as bool;
          result.scheduled = valueDes;
          break;
        case r'session':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(SessionDto),
                  )
                  as SessionDto?;
          if (valueDes == null) continue;
          result.session.replace(valueDes);
          break;
        case r'students':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(SyncAttendanceResponseDtoStudentsInner),
                    ]),
                  )
                  as BuiltList<SyncAttendanceResponseDtoStudentsInner>;
          result.students.replace(valueDes);
          break;
        case r'results':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(SyncAttendanceResponseDtoResultsInner),
                    ]),
                  )
                  as BuiltList<SyncAttendanceResponseDtoResultsInner>;
          result.results.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SyncAttendanceResponseDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SyncAttendanceResponseDtoBuilder();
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
