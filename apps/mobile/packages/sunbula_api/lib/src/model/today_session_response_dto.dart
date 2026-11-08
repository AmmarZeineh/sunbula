//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:sunbula_api/src/model/session_dto.dart';
import 'package:sunbula_api/src/model/sync_attendance_response_dto_students_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'today_session_response_dto.g.dart';

/// TodaySessionResponseDto
///
/// Properties:
/// * [date]
/// * [scheduled]
/// * [session]
/// * [students]
@BuiltValue()
abstract class TodaySessionResponseDto
    implements Built<TodaySessionResponseDto, TodaySessionResponseDtoBuilder> {
  @BuiltValueField(wireName: r'date')
  String get date;

  @BuiltValueField(wireName: r'scheduled')
  bool get scheduled;

  @BuiltValueField(wireName: r'session')
  SessionDto? get session;

  @BuiltValueField(wireName: r'students')
  BuiltList<SyncAttendanceResponseDtoStudentsInner> get students;

  TodaySessionResponseDto._();

  factory TodaySessionResponseDto([
    void updates(TodaySessionResponseDtoBuilder b),
  ]) = _$TodaySessionResponseDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TodaySessionResponseDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TodaySessionResponseDto> get serializer =>
      _$TodaySessionResponseDtoSerializer();
}

class _$TodaySessionResponseDtoSerializer
    implements PrimitiveSerializer<TodaySessionResponseDto> {
  @override
  final Iterable<Type> types = const [
    TodaySessionResponseDto,
    _$TodaySessionResponseDto,
  ];

  @override
  final String wireName = r'TodaySessionResponseDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TodaySessionResponseDto object, {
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
  }

  @override
  Object serialize(
    Serializers serializers,
    TodaySessionResponseDto object, {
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
    required TodaySessionResponseDtoBuilder result,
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TodaySessionResponseDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TodaySessionResponseDtoBuilder();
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
