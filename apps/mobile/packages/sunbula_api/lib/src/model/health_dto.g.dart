// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const HealthDtoStatusEnum _$healthDtoStatusEnum_ok =
    const HealthDtoStatusEnum._('ok');

HealthDtoStatusEnum _$healthDtoStatusEnumValueOf(String name) {
  switch (name) {
    case 'ok':
      return _$healthDtoStatusEnum_ok;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<HealthDtoStatusEnum> _$healthDtoStatusEnumValues =
    BuiltSet<HealthDtoStatusEnum>(const <HealthDtoStatusEnum>[
      _$healthDtoStatusEnum_ok,
    ]);

Serializer<HealthDtoStatusEnum> _$healthDtoStatusEnumSerializer =
    _$HealthDtoStatusEnumSerializer();

class _$HealthDtoStatusEnumSerializer
    implements PrimitiveSerializer<HealthDtoStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{'ok': 'ok'};
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ok': 'ok',
  };

  @override
  final Iterable<Type> types = const <Type>[HealthDtoStatusEnum];
  @override
  final String wireName = 'HealthDtoStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    HealthDtoStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  HealthDtoStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => HealthDtoStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$HealthDto extends HealthDto {
  @override
  final HealthDtoStatusEnum status;

  factory _$HealthDto([void Function(HealthDtoBuilder)? updates]) =>
      (HealthDtoBuilder()..update(updates))._build();

  _$HealthDto._({required this.status}) : super._();
  @override
  HealthDto rebuild(void Function(HealthDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  HealthDtoBuilder toBuilder() => HealthDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is HealthDto && status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'HealthDto',
    )..add('status', status)).toString();
  }
}

class HealthDtoBuilder implements Builder<HealthDto, HealthDtoBuilder> {
  _$HealthDto? _$v;

  HealthDtoStatusEnum? _status;
  HealthDtoStatusEnum? get status => _$this._status;
  set status(HealthDtoStatusEnum? status) => _$this._status = status;

  HealthDtoBuilder() {
    HealthDto._defaults(this);
  }

  HealthDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(HealthDto other) {
    _$v = other as _$HealthDto;
  }

  @override
  void update(void Function(HealthDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  HealthDto build() => _build();

  _$HealthDto _build() {
    final _$result =
        _$v ??
        _$HealthDto._(
          status: BuiltValueNullFieldError.checkNotNull(
            status,
            r'HealthDto',
            'status',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
