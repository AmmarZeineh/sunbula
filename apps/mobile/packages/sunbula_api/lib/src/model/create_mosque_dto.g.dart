// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_mosque_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CreateMosqueDto extends CreateMosqueDto {
  @override
  final String name;
  @override
  final String managerPhone;
  @override
  final String managerName;

  factory _$CreateMosqueDto([void Function(CreateMosqueDtoBuilder)? updates]) =>
      (CreateMosqueDtoBuilder()..update(updates))._build();

  _$CreateMosqueDto._({
    required this.name,
    required this.managerPhone,
    required this.managerName,
  }) : super._();
  @override
  CreateMosqueDto rebuild(void Function(CreateMosqueDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CreateMosqueDtoBuilder toBuilder() => CreateMosqueDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CreateMosqueDto &&
        name == other.name &&
        managerPhone == other.managerPhone &&
        managerName == other.managerName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, managerPhone.hashCode);
    _$hash = $jc(_$hash, managerName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CreateMosqueDto')
          ..add('name', name)
          ..add('managerPhone', managerPhone)
          ..add('managerName', managerName))
        .toString();
  }
}

class CreateMosqueDtoBuilder
    implements Builder<CreateMosqueDto, CreateMosqueDtoBuilder> {
  _$CreateMosqueDto? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _managerPhone;
  String? get managerPhone => _$this._managerPhone;
  set managerPhone(String? managerPhone) => _$this._managerPhone = managerPhone;

  String? _managerName;
  String? get managerName => _$this._managerName;
  set managerName(String? managerName) => _$this._managerName = managerName;

  CreateMosqueDtoBuilder() {
    CreateMosqueDto._defaults(this);
  }

  CreateMosqueDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _managerPhone = $v.managerPhone;
      _managerName = $v.managerName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CreateMosqueDto other) {
    _$v = other as _$CreateMosqueDto;
  }

  @override
  void update(void Function(CreateMosqueDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CreateMosqueDto build() => _build();

  _$CreateMosqueDto _build() {
    final _$result =
        _$v ??
        _$CreateMosqueDto._(
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'CreateMosqueDto',
            'name',
          ),
          managerPhone: BuiltValueNullFieldError.checkNotNull(
            managerPhone,
            r'CreateMosqueDto',
            'managerPhone',
          ),
          managerName: BuiltValueNullFieldError.checkNotNull(
            managerName,
            r'CreateMosqueDto',
            'managerName',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
