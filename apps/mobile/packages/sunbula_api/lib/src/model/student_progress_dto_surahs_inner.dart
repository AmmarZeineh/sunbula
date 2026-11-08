//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'student_progress_dto_surahs_inner.g.dart';

/// StudentProgressDtoSurahsInner
///
/// Properties:
/// * [surah]
/// * [status]
@BuiltValue()
abstract class StudentProgressDtoSurahsInner
    implements
        Built<
          StudentProgressDtoSurahsInner,
          StudentProgressDtoSurahsInnerBuilder
        > {
  @BuiltValueField(wireName: r'surah')
  int get surah;

  @BuiltValueField(wireName: r'status')
  StudentProgressDtoSurahsInnerStatusEnum get status;
  // enum statusEnum {  FULL,  PARTIAL,  NONE,  };

  StudentProgressDtoSurahsInner._();

  factory StudentProgressDtoSurahsInner([
    void updates(StudentProgressDtoSurahsInnerBuilder b),
  ]) = _$StudentProgressDtoSurahsInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StudentProgressDtoSurahsInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StudentProgressDtoSurahsInner> get serializer =>
      _$StudentProgressDtoSurahsInnerSerializer();
}

class _$StudentProgressDtoSurahsInnerSerializer
    implements PrimitiveSerializer<StudentProgressDtoSurahsInner> {
  @override
  final Iterable<Type> types = const [
    StudentProgressDtoSurahsInner,
    _$StudentProgressDtoSurahsInner,
  ];

  @override
  final String wireName = r'StudentProgressDtoSurahsInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StudentProgressDtoSurahsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'surah';
    yield serializers.serialize(
      object.surah,
      specifiedType: const FullType(int),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(StudentProgressDtoSurahsInnerStatusEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StudentProgressDtoSurahsInner object, {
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
    required StudentProgressDtoSurahsInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'surah':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.surah = valueDes;
          break;
        case r'status':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(
                      StudentProgressDtoSurahsInnerStatusEnum,
                    ),
                  )
                  as StudentProgressDtoSurahsInnerStatusEnum;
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
  StudentProgressDtoSurahsInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StudentProgressDtoSurahsInnerBuilder();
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

class StudentProgressDtoSurahsInnerStatusEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'FULL')
  static const StudentProgressDtoSurahsInnerStatusEnum FULL =
      _$studentProgressDtoSurahsInnerStatusEnum_FULL;
  @BuiltValueEnumConst(wireName: r'PARTIAL')
  static const StudentProgressDtoSurahsInnerStatusEnum PARTIAL =
      _$studentProgressDtoSurahsInnerStatusEnum_PARTIAL;
  @BuiltValueEnumConst(wireName: r'NONE')
  static const StudentProgressDtoSurahsInnerStatusEnum NONE =
      _$studentProgressDtoSurahsInnerStatusEnum_NONE;

  static Serializer<StudentProgressDtoSurahsInnerStatusEnum> get serializer =>
      _$studentProgressDtoSurahsInnerStatusEnumSerializer;

  const StudentProgressDtoSurahsInnerStatusEnum._(String name) : super(name);

  static BuiltSet<StudentProgressDtoSurahsInnerStatusEnum> get values =>
      _$studentProgressDtoSurahsInnerStatusEnumValues;
  static StudentProgressDtoSurahsInnerStatusEnum valueOf(String name) =>
      _$studentProgressDtoSurahsInnerStatusEnumValueOf(name);
}
