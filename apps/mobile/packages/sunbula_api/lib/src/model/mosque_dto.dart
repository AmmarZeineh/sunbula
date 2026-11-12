//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mosque_dto.g.dart';

/// MosqueDto
///
/// Properties:
/// * [id]
/// * [name]
/// * [status]
/// * [managerAccountId]
/// * [managerPhone]
/// * [managerName]
/// * [managerJoined]
/// * [createdAt]
/// * [deactivatedAt]
@BuiltValue()
abstract class MosqueDto implements Built<MosqueDto, MosqueDtoBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'status')
  MosqueDtoStatusEnum get status;
  // enum statusEnum {  ACTIVE,  DEACTIVATED,  };

  @BuiltValueField(wireName: r'managerAccountId')
  String get managerAccountId;

  @BuiltValueField(wireName: r'managerPhone')
  String get managerPhone;

  @BuiltValueField(wireName: r'managerName')
  String? get managerName;

  @BuiltValueField(wireName: r'managerJoined')
  bool get managerJoined;

  @BuiltValueField(wireName: r'createdAt')
  String get createdAt;

  @BuiltValueField(wireName: r'deactivatedAt')
  String? get deactivatedAt;

  MosqueDto._();

  factory MosqueDto([void updates(MosqueDtoBuilder b)]) = _$MosqueDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MosqueDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MosqueDto> get serializer => _$MosqueDtoSerializer();
}

class _$MosqueDtoSerializer implements PrimitiveSerializer<MosqueDto> {
  @override
  final Iterable<Type> types = const [MosqueDto, _$MosqueDto];

  @override
  final String wireName = r'MosqueDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MosqueDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(MosqueDtoStatusEnum),
    );
    yield r'managerAccountId';
    yield serializers.serialize(
      object.managerAccountId,
      specifiedType: const FullType(String),
    );
    yield r'managerPhone';
    yield serializers.serialize(
      object.managerPhone,
      specifiedType: const FullType(String),
    );
    yield r'managerName';
    yield object.managerName == null
        ? null
        : serializers.serialize(
            object.managerName,
            specifiedType: const FullType.nullable(String),
          );
    yield r'managerJoined';
    yield serializers.serialize(
      object.managerJoined,
      specifiedType: const FullType(bool),
    );
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(String),
    );
    yield r'deactivatedAt';
    yield object.deactivatedAt == null
        ? null
        : serializers.serialize(
            object.deactivatedAt,
            specifiedType: const FullType.nullable(String),
          );
  }

  @override
  Object serialize(
    Serializers serializers,
    MosqueDto object, {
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
    required MosqueDtoBuilder result,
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
        case r'name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.name = valueDes;
          break;
        case r'status':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(MosqueDtoStatusEnum),
                  )
                  as MosqueDtoStatusEnum;
          result.status = valueDes;
          break;
        case r'managerAccountId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.managerAccountId = valueDes;
          break;
        case r'managerPhone':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.managerPhone = valueDes;
          break;
        case r'managerName':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.managerName = valueDes;
          break;
        case r'managerJoined':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(bool),
                  )
                  as bool;
          result.managerJoined = valueDes;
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
        case r'deactivatedAt':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.deactivatedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MosqueDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MosqueDtoBuilder();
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

class MosqueDtoStatusEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'ACTIVE')
  static const MosqueDtoStatusEnum ACTIVE = _$mosqueDtoStatusEnum_ACTIVE;
  @BuiltValueEnumConst(wireName: r'DEACTIVATED')
  static const MosqueDtoStatusEnum DEACTIVATED =
      _$mosqueDtoStatusEnum_DEACTIVATED;

  static Serializer<MosqueDtoStatusEnum> get serializer =>
      _$mosqueDtoStatusEnumSerializer;

  const MosqueDtoStatusEnum._(String name) : super(name);

  static BuiltSet<MosqueDtoStatusEnum> get values =>
      _$mosqueDtoStatusEnumValues;
  static MosqueDtoStatusEnum valueOf(String name) =>
      _$mosqueDtoStatusEnumValueOf(name);
}
