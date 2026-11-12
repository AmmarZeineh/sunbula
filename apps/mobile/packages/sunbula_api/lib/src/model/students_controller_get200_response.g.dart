// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'students_controller_get200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const StudentsControllerGet200ResponseGenderEnum
_$studentsControllerGet200ResponseGenderEnum_MALE =
    const StudentsControllerGet200ResponseGenderEnum._('MALE');
const StudentsControllerGet200ResponseGenderEnum
_$studentsControllerGet200ResponseGenderEnum_FEMALE =
    const StudentsControllerGet200ResponseGenderEnum._('FEMALE');

StudentsControllerGet200ResponseGenderEnum
_$studentsControllerGet200ResponseGenderEnumValueOf(String name) {
  switch (name) {
    case 'MALE':
      return _$studentsControllerGet200ResponseGenderEnum_MALE;
    case 'FEMALE':
      return _$studentsControllerGet200ResponseGenderEnum_FEMALE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentsControllerGet200ResponseGenderEnum>
_$studentsControllerGet200ResponseGenderEnumValues =
    BuiltSet<StudentsControllerGet200ResponseGenderEnum>(
      const <StudentsControllerGet200ResponseGenderEnum>[
        _$studentsControllerGet200ResponseGenderEnum_MALE,
        _$studentsControllerGet200ResponseGenderEnum_FEMALE,
      ],
    );

const StudentsControllerGet200ResponseStatusEnum
_$studentsControllerGet200ResponseStatusEnum_ACTIVE =
    const StudentsControllerGet200ResponseStatusEnum._('ACTIVE');
const StudentsControllerGet200ResponseStatusEnum
_$studentsControllerGet200ResponseStatusEnum_INACTIVE =
    const StudentsControllerGet200ResponseStatusEnum._('INACTIVE');

StudentsControllerGet200ResponseStatusEnum
_$studentsControllerGet200ResponseStatusEnumValueOf(String name) {
  switch (name) {
    case 'ACTIVE':
      return _$studentsControllerGet200ResponseStatusEnum_ACTIVE;
    case 'INACTIVE':
      return _$studentsControllerGet200ResponseStatusEnum_INACTIVE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentsControllerGet200ResponseStatusEnum>
_$studentsControllerGet200ResponseStatusEnumValues =
    BuiltSet<StudentsControllerGet200ResponseStatusEnum>(
      const <StudentsControllerGet200ResponseStatusEnum>[
        _$studentsControllerGet200ResponseStatusEnum_ACTIVE,
        _$studentsControllerGet200ResponseStatusEnum_INACTIVE,
      ],
    );

const StudentsControllerGet200ResponseViewEnum
_$studentsControllerGet200ResponseViewEnum_history =
    const StudentsControllerGet200ResponseViewEnum._('history');

StudentsControllerGet200ResponseViewEnum
_$studentsControllerGet200ResponseViewEnumValueOf(String name) {
  switch (name) {
    case 'history':
      return _$studentsControllerGet200ResponseViewEnum_history;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentsControllerGet200ResponseViewEnum>
_$studentsControllerGet200ResponseViewEnumValues =
    BuiltSet<StudentsControllerGet200ResponseViewEnum>(
      const <StudentsControllerGet200ResponseViewEnum>[
        _$studentsControllerGet200ResponseViewEnum_history,
      ],
    );

Serializer<StudentsControllerGet200ResponseGenderEnum>
_$studentsControllerGet200ResponseGenderEnumSerializer =
    _$StudentsControllerGet200ResponseGenderEnumSerializer();
Serializer<StudentsControllerGet200ResponseStatusEnum>
_$studentsControllerGet200ResponseStatusEnumSerializer =
    _$StudentsControllerGet200ResponseStatusEnumSerializer();
Serializer<StudentsControllerGet200ResponseViewEnum>
_$studentsControllerGet200ResponseViewEnumSerializer =
    _$StudentsControllerGet200ResponseViewEnumSerializer();

class _$StudentsControllerGet200ResponseGenderEnumSerializer
    implements PrimitiveSerializer<StudentsControllerGet200ResponseGenderEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'MALE': 'MALE',
    'FEMALE': 'FEMALE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'MALE': 'MALE',
    'FEMALE': 'FEMALE',
  };

  @override
  final Iterable<Type> types = const <Type>[
    StudentsControllerGet200ResponseGenderEnum,
  ];
  @override
  final String wireName = 'StudentsControllerGet200ResponseGenderEnum';

  @override
  Object serialize(
    Serializers serializers,
    StudentsControllerGet200ResponseGenderEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  StudentsControllerGet200ResponseGenderEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => StudentsControllerGet200ResponseGenderEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$StudentsControllerGet200ResponseStatusEnumSerializer
    implements PrimitiveSerializer<StudentsControllerGet200ResponseStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ACTIVE': 'ACTIVE',
    'INACTIVE': 'INACTIVE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ACTIVE': 'ACTIVE',
    'INACTIVE': 'INACTIVE',
  };

  @override
  final Iterable<Type> types = const <Type>[
    StudentsControllerGet200ResponseStatusEnum,
  ];
  @override
  final String wireName = 'StudentsControllerGet200ResponseStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    StudentsControllerGet200ResponseStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  StudentsControllerGet200ResponseStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => StudentsControllerGet200ResponseStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$StudentsControllerGet200ResponseViewEnumSerializer
    implements PrimitiveSerializer<StudentsControllerGet200ResponseViewEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'history': 'history',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'history': 'history',
  };

  @override
  final Iterable<Type> types = const <Type>[
    StudentsControllerGet200ResponseViewEnum,
  ];
  @override
  final String wireName = 'StudentsControllerGet200ResponseViewEnum';

  @override
  Object serialize(
    Serializers serializers,
    StudentsControllerGet200ResponseViewEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  StudentsControllerGet200ResponseViewEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => StudentsControllerGet200ResponseViewEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$StudentsControllerGet200Response
    extends StudentsControllerGet200Response {
  @override
  final OneOf oneOf;

  factory _$StudentsControllerGet200Response([
    void Function(StudentsControllerGet200ResponseBuilder)? updates,
  ]) => (StudentsControllerGet200ResponseBuilder()..update(updates))._build();

  _$StudentsControllerGet200Response._({required this.oneOf}) : super._();
  @override
  StudentsControllerGet200Response rebuild(
    void Function(StudentsControllerGet200ResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  StudentsControllerGet200ResponseBuilder toBuilder() =>
      StudentsControllerGet200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StudentsControllerGet200Response && oneOf == other.oneOf;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, oneOf.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'StudentsControllerGet200Response',
    )..add('oneOf', oneOf)).toString();
  }
}

class StudentsControllerGet200ResponseBuilder
    implements
        Builder<
          StudentsControllerGet200Response,
          StudentsControllerGet200ResponseBuilder
        > {
  _$StudentsControllerGet200Response? _$v;

  OneOf? _oneOf;
  OneOf? get oneOf => _$this._oneOf;
  set oneOf(OneOf? oneOf) => _$this._oneOf = oneOf;

  StudentsControllerGet200ResponseBuilder() {
    StudentsControllerGet200Response._defaults(this);
  }

  StudentsControllerGet200ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _oneOf = $v.oneOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StudentsControllerGet200Response other) {
    _$v = other as _$StudentsControllerGet200Response;
  }

  @override
  void update(void Function(StudentsControllerGet200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StudentsControllerGet200Response build() => _build();

  _$StudentsControllerGet200Response _build() {
    final _$result =
        _$v ??
        _$StudentsControllerGet200Response._(
          oneOf: BuiltValueNullFieldError.checkNotNull(
            oneOf,
            r'StudentsControllerGet200Response',
            'oneOf',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
