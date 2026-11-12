//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'student_history_view_dto.g.dart';

/// StudentHistoryViewDto
///
/// Properties:
/// * [id]
/// * [fullName]
/// * [status]
/// * [view]
@BuiltValue()
abstract class StudentHistoryViewDto
    implements Built<StudentHistoryViewDto, StudentHistoryViewDtoBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'fullName')
  String get fullName;

  @BuiltValueField(wireName: r'status')
  StudentHistoryViewDtoStatusEnum get status;
  // enum statusEnum {  ACTIVE,  INACTIVE,  };

  @BuiltValueField(wireName: r'view')
  StudentHistoryViewDtoViewEnum get view;
  // enum viewEnum {  history,  };

  StudentHistoryViewDto._();

  factory StudentHistoryViewDto([
    void updates(StudentHistoryViewDtoBuilder b),
  ]) = _$StudentHistoryViewDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StudentHistoryViewDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StudentHistoryViewDto> get serializer =>
      _$StudentHistoryViewDtoSerializer();
}

class _$StudentHistoryViewDtoSerializer
    implements PrimitiveSerializer<StudentHistoryViewDto> {
  @override
  final Iterable<Type> types = const [
    StudentHistoryViewDto,
    _$StudentHistoryViewDto,
  ];

  @override
  final String wireName = r'StudentHistoryViewDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StudentHistoryViewDto object, {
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
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(StudentHistoryViewDtoStatusEnum),
    );
    yield r'view';
    yield serializers.serialize(
      object.view,
      specifiedType: const FullType(StudentHistoryViewDtoViewEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StudentHistoryViewDto object, {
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
    required StudentHistoryViewDtoBuilder result,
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
                    specifiedType: const FullType(
                      StudentHistoryViewDtoStatusEnum,
                    ),
                  )
                  as StudentHistoryViewDtoStatusEnum;
          result.status = valueDes;
          break;
        case r'view':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(
                      StudentHistoryViewDtoViewEnum,
                    ),
                  )
                  as StudentHistoryViewDtoViewEnum;
          result.view = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StudentHistoryViewDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StudentHistoryViewDtoBuilder();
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

class StudentHistoryViewDtoStatusEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'ACTIVE')
  static const StudentHistoryViewDtoStatusEnum ACTIVE =
      _$studentHistoryViewDtoStatusEnum_ACTIVE;
  @BuiltValueEnumConst(wireName: r'INACTIVE')
  static const StudentHistoryViewDtoStatusEnum INACTIVE =
      _$studentHistoryViewDtoStatusEnum_INACTIVE;

  static Serializer<StudentHistoryViewDtoStatusEnum> get serializer =>
      _$studentHistoryViewDtoStatusEnumSerializer;

  const StudentHistoryViewDtoStatusEnum._(String name) : super(name);

  static BuiltSet<StudentHistoryViewDtoStatusEnum> get values =>
      _$studentHistoryViewDtoStatusEnumValues;
  static StudentHistoryViewDtoStatusEnum valueOf(String name) =>
      _$studentHistoryViewDtoStatusEnumValueOf(name);
}

class StudentHistoryViewDtoViewEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'history')
  static const StudentHistoryViewDtoViewEnum history =
      _$studentHistoryViewDtoViewEnum_history;

  static Serializer<StudentHistoryViewDtoViewEnum> get serializer =>
      _$studentHistoryViewDtoViewEnumSerializer;

  const StudentHistoryViewDtoViewEnum._(String name) : super(name);

  static BuiltSet<StudentHistoryViewDtoViewEnum> get values =>
      _$studentHistoryViewDtoViewEnumValues;
  static StudentHistoryViewDtoViewEnum valueOf(String name) =>
      _$studentHistoryViewDtoViewEnumValueOf(name);
}
