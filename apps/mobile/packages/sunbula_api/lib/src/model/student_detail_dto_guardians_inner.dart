//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'student_detail_dto_guardians_inner.g.dart';

/// StudentDetailDtoGuardiansInner
///
/// Properties:
/// * [accountId]
/// * [phone]
/// * [name]
/// * [addedAt]
@BuiltValue()
abstract class StudentDetailDtoGuardiansInner
    implements
        Built<
          StudentDetailDtoGuardiansInner,
          StudentDetailDtoGuardiansInnerBuilder
        > {
  @BuiltValueField(wireName: r'accountId')
  String get accountId;

  @BuiltValueField(wireName: r'phone')
  String get phone;

  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'addedAt')
  String get addedAt;

  StudentDetailDtoGuardiansInner._();

  factory StudentDetailDtoGuardiansInner([
    void updates(StudentDetailDtoGuardiansInnerBuilder b),
  ]) = _$StudentDetailDtoGuardiansInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StudentDetailDtoGuardiansInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StudentDetailDtoGuardiansInner> get serializer =>
      _$StudentDetailDtoGuardiansInnerSerializer();
}

class _$StudentDetailDtoGuardiansInnerSerializer
    implements PrimitiveSerializer<StudentDetailDtoGuardiansInner> {
  @override
  final Iterable<Type> types = const [
    StudentDetailDtoGuardiansInner,
    _$StudentDetailDtoGuardiansInner,
  ];

  @override
  final String wireName = r'StudentDetailDtoGuardiansInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StudentDetailDtoGuardiansInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'accountId';
    yield serializers.serialize(
      object.accountId,
      specifiedType: const FullType(String),
    );
    yield r'phone';
    yield serializers.serialize(
      object.phone,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield object.name == null
        ? null
        : serializers.serialize(
            object.name,
            specifiedType: const FullType.nullable(String),
          );
    yield r'addedAt';
    yield serializers.serialize(
      object.addedAt,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StudentDetailDtoGuardiansInner object, {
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
    required StudentDetailDtoGuardiansInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'accountId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.accountId = valueDes;
          break;
        case r'phone':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.phone = valueDes;
          break;
        case r'name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.name = valueDes;
          break;
        case r'addedAt':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.addedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StudentDetailDtoGuardiansInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StudentDetailDtoGuardiansInnerBuilder();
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
