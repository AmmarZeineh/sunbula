//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mosque_overview_dto_circles_inner.g.dart';

/// MosqueOverviewDtoCirclesInner
///
/// Properties:
/// * [circleId]
/// * [name]
/// * [teacherName]
/// * [teacherPhone]
/// * [studentCount]
/// * [attendanceRate]
/// * [pagesRecited]
@BuiltValue()
abstract class MosqueOverviewDtoCirclesInner
    implements
        Built<
          MosqueOverviewDtoCirclesInner,
          MosqueOverviewDtoCirclesInnerBuilder
        > {
  @BuiltValueField(wireName: r'circleId')
  String get circleId;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'teacherName')
  String? get teacherName;

  @BuiltValueField(wireName: r'teacherPhone')
  String get teacherPhone;

  @BuiltValueField(wireName: r'studentCount')
  int get studentCount;

  @BuiltValueField(wireName: r'attendanceRate')
  num? get attendanceRate;

  @BuiltValueField(wireName: r'pagesRecited')
  int get pagesRecited;

  MosqueOverviewDtoCirclesInner._();

  factory MosqueOverviewDtoCirclesInner([
    void updates(MosqueOverviewDtoCirclesInnerBuilder b),
  ]) = _$MosqueOverviewDtoCirclesInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MosqueOverviewDtoCirclesInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MosqueOverviewDtoCirclesInner> get serializer =>
      _$MosqueOverviewDtoCirclesInnerSerializer();
}

class _$MosqueOverviewDtoCirclesInnerSerializer
    implements PrimitiveSerializer<MosqueOverviewDtoCirclesInner> {
  @override
  final Iterable<Type> types = const [
    MosqueOverviewDtoCirclesInner,
    _$MosqueOverviewDtoCirclesInner,
  ];

  @override
  final String wireName = r'MosqueOverviewDtoCirclesInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MosqueOverviewDtoCirclesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'circleId';
    yield serializers.serialize(
      object.circleId,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'teacherName';
    yield object.teacherName == null
        ? null
        : serializers.serialize(
            object.teacherName,
            specifiedType: const FullType.nullable(String),
          );
    yield r'teacherPhone';
    yield serializers.serialize(
      object.teacherPhone,
      specifiedType: const FullType(String),
    );
    yield r'studentCount';
    yield serializers.serialize(
      object.studentCount,
      specifiedType: const FullType(int),
    );
    yield r'attendanceRate';
    yield object.attendanceRate == null
        ? null
        : serializers.serialize(
            object.attendanceRate,
            specifiedType: const FullType.nullable(num),
          );
    yield r'pagesRecited';
    yield serializers.serialize(
      object.pagesRecited,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MosqueOverviewDtoCirclesInner object, {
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
    required MosqueOverviewDtoCirclesInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'circleId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.circleId = valueDes;
          break;
        case r'name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.name = valueDes;
          break;
        case r'teacherName':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.teacherName = valueDes;
          break;
        case r'teacherPhone':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.teacherPhone = valueDes;
          break;
        case r'studentCount':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.studentCount = valueDes;
          break;
        case r'attendanceRate':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(num),
                  )
                  as num?;
          if (valueDes == null) continue;
          result.attendanceRate = valueDes;
          break;
        case r'pagesRecited':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.pagesRecited = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MosqueOverviewDtoCirclesInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MosqueOverviewDtoCirclesInnerBuilder();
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
