//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'paper_history_entry_dto.g.dart';

/// PaperHistoryEntryDto
///
/// Properties:
/// * [id]
/// * [studentId]
/// * [mosqueId]
/// * [kind]
/// * [number]
/// * [status]
/// * [enteredBy]
/// * [enteredAt]
/// * [revokedAt]
/// * [revokedBy]
@BuiltValue()
abstract class PaperHistoryEntryDto
    implements Built<PaperHistoryEntryDto, PaperHistoryEntryDtoBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  @BuiltValueField(wireName: r'mosqueId')
  String get mosqueId;

  @BuiltValueField(wireName: r'kind')
  PaperHistoryEntryDtoKindEnum get kind;
  // enum kindEnum {  JUZ,  SURAH,  };

  @BuiltValueField(wireName: r'number')
  int get number;

  @BuiltValueField(wireName: r'status')
  PaperHistoryEntryDtoStatusEnum get status;
  // enum statusEnum {  ACTIVE,  REVOKED,  };

  @BuiltValueField(wireName: r'enteredBy')
  String get enteredBy;

  @BuiltValueField(wireName: r'enteredAt')
  String get enteredAt;

  @BuiltValueField(wireName: r'revokedAt')
  String? get revokedAt;

  @BuiltValueField(wireName: r'revokedBy')
  String? get revokedBy;

  PaperHistoryEntryDto._();

  factory PaperHistoryEntryDto([void updates(PaperHistoryEntryDtoBuilder b)]) =
      _$PaperHistoryEntryDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PaperHistoryEntryDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PaperHistoryEntryDto> get serializer =>
      _$PaperHistoryEntryDtoSerializer();
}

class _$PaperHistoryEntryDtoSerializer
    implements PrimitiveSerializer<PaperHistoryEntryDto> {
  @override
  final Iterable<Type> types = const [
    PaperHistoryEntryDto,
    _$PaperHistoryEntryDto,
  ];

  @override
  final String wireName = r'PaperHistoryEntryDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PaperHistoryEntryDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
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
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(PaperHistoryEntryDtoKindEnum),
    );
    yield r'number';
    yield serializers.serialize(
      object.number,
      specifiedType: const FullType(int),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(PaperHistoryEntryDtoStatusEnum),
    );
    yield r'enteredBy';
    yield serializers.serialize(
      object.enteredBy,
      specifiedType: const FullType(String),
    );
    yield r'enteredAt';
    yield serializers.serialize(
      object.enteredAt,
      specifiedType: const FullType(String),
    );
    yield r'revokedAt';
    yield object.revokedAt == null
        ? null
        : serializers.serialize(
            object.revokedAt,
            specifiedType: const FullType.nullable(String),
          );
    yield r'revokedBy';
    yield object.revokedBy == null
        ? null
        : serializers.serialize(
            object.revokedBy,
            specifiedType: const FullType.nullable(String),
          );
  }

  @override
  Object serialize(
    Serializers serializers,
    PaperHistoryEntryDto object, {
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
    required PaperHistoryEntryDtoBuilder result,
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
        case r'kind':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(PaperHistoryEntryDtoKindEnum),
                  )
                  as PaperHistoryEntryDtoKindEnum;
          result.kind = valueDes;
          break;
        case r'number':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.number = valueDes;
          break;
        case r'status':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(
                      PaperHistoryEntryDtoStatusEnum,
                    ),
                  )
                  as PaperHistoryEntryDtoStatusEnum;
          result.status = valueDes;
          break;
        case r'enteredBy':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.enteredBy = valueDes;
          break;
        case r'enteredAt':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.enteredAt = valueDes;
          break;
        case r'revokedAt':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.revokedAt = valueDes;
          break;
        case r'revokedBy':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.revokedBy = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PaperHistoryEntryDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PaperHistoryEntryDtoBuilder();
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

class PaperHistoryEntryDtoKindEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'JUZ')
  static const PaperHistoryEntryDtoKindEnum JUZ =
      _$paperHistoryEntryDtoKindEnum_JUZ;
  @BuiltValueEnumConst(wireName: r'SURAH')
  static const PaperHistoryEntryDtoKindEnum SURAH =
      _$paperHistoryEntryDtoKindEnum_SURAH;

  static Serializer<PaperHistoryEntryDtoKindEnum> get serializer =>
      _$paperHistoryEntryDtoKindEnumSerializer;

  const PaperHistoryEntryDtoKindEnum._(String name) : super(name);

  static BuiltSet<PaperHistoryEntryDtoKindEnum> get values =>
      _$paperHistoryEntryDtoKindEnumValues;
  static PaperHistoryEntryDtoKindEnum valueOf(String name) =>
      _$paperHistoryEntryDtoKindEnumValueOf(name);
}

class PaperHistoryEntryDtoStatusEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'ACTIVE')
  static const PaperHistoryEntryDtoStatusEnum ACTIVE =
      _$paperHistoryEntryDtoStatusEnum_ACTIVE;
  @BuiltValueEnumConst(wireName: r'REVOKED')
  static const PaperHistoryEntryDtoStatusEnum REVOKED =
      _$paperHistoryEntryDtoStatusEnum_REVOKED;

  static Serializer<PaperHistoryEntryDtoStatusEnum> get serializer =>
      _$paperHistoryEntryDtoStatusEnumSerializer;

  const PaperHistoryEntryDtoStatusEnum._(String name) : super(name);

  static BuiltSet<PaperHistoryEntryDtoStatusEnum> get values =>
      _$paperHistoryEntryDtoStatusEnumValues;
  static PaperHistoryEntryDtoStatusEnum valueOf(String name) =>
      _$paperHistoryEntryDtoStatusEnumValueOf(name);
}
