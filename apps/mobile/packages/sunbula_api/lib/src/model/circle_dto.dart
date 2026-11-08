//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'circle_dto.g.dart';

/// CircleDto
///
/// Properties:
/// * [id]
/// * [mosqueId]
/// * [name]
/// * [teacherAccountId]
/// * [teacherPhone]
/// * [teacherName]
/// * [scheduleDays]
/// * [status]
/// * [createdAt]
/// * [archivedAt]
@BuiltValue()
abstract class CircleDto implements Built<CircleDto, CircleDtoBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'mosqueId')
  String get mosqueId;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'teacherAccountId')
  String get teacherAccountId;

  @BuiltValueField(wireName: r'teacherPhone')
  String get teacherPhone;

  @BuiltValueField(wireName: r'teacherName')
  String? get teacherName;

  @BuiltValueField(wireName: r'scheduleDays')
  BuiltList<num> get scheduleDays;

  @BuiltValueField(wireName: r'status')
  CircleDtoStatusEnum get status;
  // enum statusEnum {  ACTIVE,  ARCHIVED,  };

  @BuiltValueField(wireName: r'createdAt')
  String get createdAt;

  @BuiltValueField(wireName: r'archivedAt')
  String? get archivedAt;

  CircleDto._();

  factory CircleDto([void updates(CircleDtoBuilder b)]) = _$CircleDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CircleDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CircleDto> get serializer => _$CircleDtoSerializer();
}

class _$CircleDtoSerializer implements PrimitiveSerializer<CircleDto> {
  @override
  final Iterable<Type> types = const [CircleDto, _$CircleDto];

  @override
  final String wireName = r'CircleDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CircleDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'mosqueId';
    yield serializers.serialize(
      object.mosqueId,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'teacherAccountId';
    yield serializers.serialize(
      object.teacherAccountId,
      specifiedType: const FullType(String),
    );
    yield r'teacherPhone';
    yield serializers.serialize(
      object.teacherPhone,
      specifiedType: const FullType(String),
    );
    yield r'teacherName';
    yield object.teacherName == null
        ? null
        : serializers.serialize(
            object.teacherName,
            specifiedType: const FullType.nullable(String),
          );
    yield r'scheduleDays';
    yield serializers.serialize(
      object.scheduleDays,
      specifiedType: const FullType(BuiltList, [FullType(num)]),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(CircleDtoStatusEnum),
    );
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(String),
    );
    yield r'archivedAt';
    yield object.archivedAt == null
        ? null
        : serializers.serialize(
            object.archivedAt,
            specifiedType: const FullType.nullable(String),
          );
  }

  @override
  Object serialize(
    Serializers serializers,
    CircleDto object, {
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
    required CircleDtoBuilder result,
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
        case r'mosqueId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.mosqueId = valueDes;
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
        case r'teacherAccountId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.teacherAccountId = valueDes;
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
        case r'scheduleDays':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [FullType(num)]),
                  )
                  as BuiltList<num>;
          result.scheduleDays.replace(valueDes);
          break;
        case r'status':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(CircleDtoStatusEnum),
                  )
                  as CircleDtoStatusEnum;
          result.status = valueDes;
          break;
        case r'createdAt':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.createdAt = valueDes;
          break;
        case r'archivedAt':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.archivedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CircleDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CircleDtoBuilder();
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

class CircleDtoStatusEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'ACTIVE')
  static const CircleDtoStatusEnum ACTIVE = _$circleDtoStatusEnum_ACTIVE;
  @BuiltValueEnumConst(wireName: r'ARCHIVED')
  static const CircleDtoStatusEnum ARCHIVED = _$circleDtoStatusEnum_ARCHIVED;

  static Serializer<CircleDtoStatusEnum> get serializer =>
      _$circleDtoStatusEnumSerializer;

  const CircleDtoStatusEnum._(String name) : super(name);

  static BuiltSet<CircleDtoStatusEnum> get values =>
      _$circleDtoStatusEnumValues;
  static CircleDtoStatusEnum valueOf(String name) =>
      _$circleDtoStatusEnumValueOf(name);
}
