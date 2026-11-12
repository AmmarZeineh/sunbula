//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'sync_attendance_response_dto_results_inner.g.dart';

/// SyncAttendanceResponseDtoResultsInner
///
/// Properties:
/// * [clientRecordId]
/// * [outcome]
/// * [code]
@BuiltValue()
abstract class SyncAttendanceResponseDtoResultsInner
    implements
        Built<
          SyncAttendanceResponseDtoResultsInner,
          SyncAttendanceResponseDtoResultsInnerBuilder
        > {
  @BuiltValueField(wireName: r'clientRecordId')
  String get clientRecordId;

  @BuiltValueField(wireName: r'outcome')
  SyncAttendanceResponseDtoResultsInnerOutcomeEnum get outcome;
  // enum outcomeEnum {  applied,  unchanged,  rejected,  };

  @BuiltValueField(wireName: r'code')
  String? get code;

  SyncAttendanceResponseDtoResultsInner._();

  factory SyncAttendanceResponseDtoResultsInner([
    void updates(SyncAttendanceResponseDtoResultsInnerBuilder b),
  ]) = _$SyncAttendanceResponseDtoResultsInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SyncAttendanceResponseDtoResultsInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SyncAttendanceResponseDtoResultsInner> get serializer =>
      _$SyncAttendanceResponseDtoResultsInnerSerializer();
}

class _$SyncAttendanceResponseDtoResultsInnerSerializer
    implements PrimitiveSerializer<SyncAttendanceResponseDtoResultsInner> {
  @override
  final Iterable<Type> types = const [
    SyncAttendanceResponseDtoResultsInner,
    _$SyncAttendanceResponseDtoResultsInner,
  ];

  @override
  final String wireName = r'SyncAttendanceResponseDtoResultsInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SyncAttendanceResponseDtoResultsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'clientRecordId';
    yield serializers.serialize(
      object.clientRecordId,
      specifiedType: const FullType(String),
    );
    yield r'outcome';
    yield serializers.serialize(
      object.outcome,
      specifiedType: const FullType(
        SyncAttendanceResponseDtoResultsInnerOutcomeEnum,
      ),
    );
    if (object.code != null) {
      yield r'code';
      yield serializers.serialize(
        object.code,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SyncAttendanceResponseDtoResultsInner object, {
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
    required SyncAttendanceResponseDtoResultsInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'clientRecordId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.clientRecordId = valueDes;
          break;
        case r'outcome':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(
                      SyncAttendanceResponseDtoResultsInnerOutcomeEnum,
                    ),
                  )
                  as SyncAttendanceResponseDtoResultsInnerOutcomeEnum;
          result.outcome = valueDes;
          break;
        case r'code':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.code = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SyncAttendanceResponseDtoResultsInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SyncAttendanceResponseDtoResultsInnerBuilder();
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

class SyncAttendanceResponseDtoResultsInnerOutcomeEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'applied')
  static const SyncAttendanceResponseDtoResultsInnerOutcomeEnum applied =
      _$syncAttendanceResponseDtoResultsInnerOutcomeEnum_applied;
  @BuiltValueEnumConst(wireName: r'unchanged')
  static const SyncAttendanceResponseDtoResultsInnerOutcomeEnum unchanged =
      _$syncAttendanceResponseDtoResultsInnerOutcomeEnum_unchanged;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const SyncAttendanceResponseDtoResultsInnerOutcomeEnum rejected =
      _$syncAttendanceResponseDtoResultsInnerOutcomeEnum_rejected;

  static Serializer<SyncAttendanceResponseDtoResultsInnerOutcomeEnum>
  get serializer =>
      _$syncAttendanceResponseDtoResultsInnerOutcomeEnumSerializer;

  const SyncAttendanceResponseDtoResultsInnerOutcomeEnum._(String name)
    : super(name);

  static BuiltSet<SyncAttendanceResponseDtoResultsInnerOutcomeEnum>
  get values => _$syncAttendanceResponseDtoResultsInnerOutcomeEnumValues;
  static SyncAttendanceResponseDtoResultsInnerOutcomeEnum valueOf(
    String name,
  ) => _$syncAttendanceResponseDtoResultsInnerOutcomeEnumValueOf(name);
}
