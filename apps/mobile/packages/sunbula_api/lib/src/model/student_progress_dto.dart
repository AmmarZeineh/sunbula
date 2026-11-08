//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:sunbula_api/src/model/student_progress_dto_surahs_inner.dart';
import 'package:sunbula_api/src/model/student_progress_dto_sources.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'student_progress_dto.g.dart';

/// StudentProgressDto
///
/// Properties:
/// * [memorizedWords]
/// * [totalWords]
/// * [percent]
/// * [pages]
/// * [surahs]
/// * [sources]
@BuiltValue()
abstract class StudentProgressDto
    implements Built<StudentProgressDto, StudentProgressDtoBuilder> {
  @BuiltValueField(wireName: r'memorizedWords')
  int get memorizedWords;

  @BuiltValueField(wireName: r'totalWords')
  int get totalWords;

  @BuiltValueField(wireName: r'percent')
  num get percent;

  @BuiltValueField(wireName: r'pages')
  BuiltList<StudentProgressDtoPagesEnum> get pages;
  // enum pagesEnum {  FULL,  PARTIAL,  NONE,  };

  @BuiltValueField(wireName: r'surahs')
  BuiltList<StudentProgressDtoSurahsInner> get surahs;

  @BuiltValueField(wireName: r'sources')
  StudentProgressDtoSources get sources;

  StudentProgressDto._();

  factory StudentProgressDto([void updates(StudentProgressDtoBuilder b)]) =
      _$StudentProgressDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StudentProgressDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StudentProgressDto> get serializer =>
      _$StudentProgressDtoSerializer();
}

class _$StudentProgressDtoSerializer
    implements PrimitiveSerializer<StudentProgressDto> {
  @override
  final Iterable<Type> types = const [StudentProgressDto, _$StudentProgressDto];

  @override
  final String wireName = r'StudentProgressDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StudentProgressDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'memorizedWords';
    yield serializers.serialize(
      object.memorizedWords,
      specifiedType: const FullType(int),
    );
    yield r'totalWords';
    yield serializers.serialize(
      object.totalWords,
      specifiedType: const FullType(int),
    );
    yield r'percent';
    yield serializers.serialize(
      object.percent,
      specifiedType: const FullType(num),
    );
    yield r'pages';
    yield serializers.serialize(
      object.pages,
      specifiedType: const FullType(BuiltList, [
        FullType(StudentProgressDtoPagesEnum),
      ]),
    );
    yield r'surahs';
    yield serializers.serialize(
      object.surahs,
      specifiedType: const FullType(BuiltList, [
        FullType(StudentProgressDtoSurahsInner),
      ]),
    );
    yield r'sources';
    yield serializers.serialize(
      object.sources,
      specifiedType: const FullType(StudentProgressDtoSources),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StudentProgressDto object, {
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
    required StudentProgressDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'memorizedWords':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.memorizedWords = valueDes;
          break;
        case r'totalWords':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.totalWords = valueDes;
          break;
        case r'percent':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(num))
                  as num;
          result.percent = valueDes;
          break;
        case r'pages':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(StudentProgressDtoPagesEnum),
                    ]),
                  )
                  as BuiltList<StudentProgressDtoPagesEnum>;
          result.pages.replace(valueDes);
          break;
        case r'surahs':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(StudentProgressDtoSurahsInner),
                    ]),
                  )
                  as BuiltList<StudentProgressDtoSurahsInner>;
          result.surahs.replace(valueDes);
          break;
        case r'sources':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(StudentProgressDtoSources),
                  )
                  as StudentProgressDtoSources;
          result.sources.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StudentProgressDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StudentProgressDtoBuilder();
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

class StudentProgressDtoPagesEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'FULL')
  static const StudentProgressDtoPagesEnum FULL =
      _$studentProgressDtoPagesEnum_FULL;
  @BuiltValueEnumConst(wireName: r'PARTIAL')
  static const StudentProgressDtoPagesEnum PARTIAL =
      _$studentProgressDtoPagesEnum_PARTIAL;
  @BuiltValueEnumConst(wireName: r'NONE')
  static const StudentProgressDtoPagesEnum NONE =
      _$studentProgressDtoPagesEnum_NONE;

  static Serializer<StudentProgressDtoPagesEnum> get serializer =>
      _$studentProgressDtoPagesEnumSerializer;

  const StudentProgressDtoPagesEnum._(String name) : super(name);

  static BuiltSet<StudentProgressDtoPagesEnum> get values =>
      _$studentProgressDtoPagesEnumValues;
  static StudentProgressDtoPagesEnum valueOf(String name) =>
      _$studentProgressDtoPagesEnumValueOf(name);
}
