//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'session_dto.g.dart';

/// SessionDto
///
/// Properties:
/// * [id]
/// * [circleId]
/// * [mosqueId]
/// * [date]
/// * [kind]
/// * [openedBy]
/// * [openedAt]
@BuiltValue()
abstract class SessionDto implements Built<SessionDto, SessionDtoBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'circleId')
  String get circleId;

  @BuiltValueField(wireName: r'mosqueId')
  String get mosqueId;

  @BuiltValueField(wireName: r'date')
  String get date;

  @BuiltValueField(wireName: r'kind')
  SessionDtoKindEnum get kind;
  // enum kindEnum {  SCHEDULED,  EXTRA,  };

  @BuiltValueField(wireName: r'openedBy')
  String get openedBy;

  @BuiltValueField(wireName: r'openedAt')
  String get openedAt;

  SessionDto._();

  factory SessionDto([void updates(SessionDtoBuilder b)]) = _$SessionDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SessionDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SessionDto> get serializer => _$SessionDtoSerializer();
}

class _$SessionDtoSerializer implements PrimitiveSerializer<SessionDto> {
  @override
  final Iterable<Type> types = const [SessionDto, _$SessionDto];

  @override
  final String wireName = r'SessionDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SessionDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'circleId';
    yield serializers.serialize(
      object.circleId,
      specifiedType: const FullType(String),
    );
    yield r'mosqueId';
    yield serializers.serialize(
      object.mosqueId,
      specifiedType: const FullType(String),
    );
    yield r'date';
    yield serializers.serialize(
      object.date,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(SessionDtoKindEnum),
    );
    yield r'openedBy';
    yield serializers.serialize(
      object.openedBy,
      specifiedType: const FullType(String),
    );
    yield r'openedAt';
    yield serializers.serialize(
      object.openedAt,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SessionDto object, {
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
    required SessionDtoBuilder result,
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
        case r'circleId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.circleId = valueDes;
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
        case r'date':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.date = valueDes;
          break;
        case r'kind':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(SessionDtoKindEnum),
                  )
                  as SessionDtoKindEnum;
          result.kind = valueDes;
          break;
        case r'openedBy':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.openedBy = valueDes;
          break;
        case r'openedAt':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.openedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SessionDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SessionDtoBuilder();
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

class SessionDtoKindEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'SCHEDULED')
  static const SessionDtoKindEnum SCHEDULED = _$sessionDtoKindEnum_SCHEDULED;
  @BuiltValueEnumConst(wireName: r'EXTRA')
  static const SessionDtoKindEnum EXTRA = _$sessionDtoKindEnum_EXTRA;

  static Serializer<SessionDtoKindEnum> get serializer =>
      _$sessionDtoKindEnumSerializer;

  const SessionDtoKindEnum._(String name) : super(name);

  static BuiltSet<SessionDtoKindEnum> get values => _$sessionDtoKindEnumValues;
  static SessionDtoKindEnum valueOf(String name) =>
      _$sessionDtoKindEnumValueOf(name);
}
