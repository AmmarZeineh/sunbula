// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_guardian_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AddGuardianDto extends AddGuardianDto {
  @override
  final String phone;
  @override
  final String name;

  factory _$AddGuardianDto([void Function(AddGuardianDtoBuilder)? updates]) =>
      (AddGuardianDtoBuilder()..update(updates))._build();

  _$AddGuardianDto._({required this.phone, required this.name}) : super._();
  @override
  AddGuardianDto rebuild(void Function(AddGuardianDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AddGuardianDtoBuilder toBuilder() => AddGuardianDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AddGuardianDto &&
        phone == other.phone &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AddGuardianDto')
          ..add('phone', phone)
          ..add('name', name))
        .toString();
  }
}

class AddGuardianDtoBuilder
    implements Builder<AddGuardianDto, AddGuardianDtoBuilder> {
  _$AddGuardianDto? _$v;

  String? _phone;
  String? get phone => _$this._phone;
  set phone(String? phone) => _$this._phone = phone;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  AddGuardianDtoBuilder() {
    AddGuardianDto._defaults(this);
  }

  AddGuardianDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _phone = $v.phone;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AddGuardianDto other) {
    _$v = other as _$AddGuardianDto;
  }

  @override
  void update(void Function(AddGuardianDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AddGuardianDto build() => _build();

  _$AddGuardianDto _build() {
    final _$result =
        _$v ??
        _$AddGuardianDto._(
          phone: BuiltValueNullFieldError.checkNotNull(
            phone,
            r'AddGuardianDto',
            'phone',
          ),
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'AddGuardianDto',
            'name',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
