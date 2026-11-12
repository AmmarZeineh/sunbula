// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_admin_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AddAdminDto extends AddAdminDto {
  @override
  final String phone;
  @override
  final String fullName;

  factory _$AddAdminDto([void Function(AddAdminDtoBuilder)? updates]) =>
      (AddAdminDtoBuilder()..update(updates))._build();

  _$AddAdminDto._({required this.phone, required this.fullName}) : super._();
  @override
  AddAdminDto rebuild(void Function(AddAdminDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AddAdminDtoBuilder toBuilder() => AddAdminDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AddAdminDto &&
        phone == other.phone &&
        fullName == other.fullName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, fullName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AddAdminDto')
          ..add('phone', phone)
          ..add('fullName', fullName))
        .toString();
  }
}

class AddAdminDtoBuilder implements Builder<AddAdminDto, AddAdminDtoBuilder> {
  _$AddAdminDto? _$v;

  String? _phone;
  String? get phone => _$this._phone;
  set phone(String? phone) => _$this._phone = phone;

  String? _fullName;
  String? get fullName => _$this._fullName;
  set fullName(String? fullName) => _$this._fullName = fullName;

  AddAdminDtoBuilder() {
    AddAdminDto._defaults(this);
  }

  AddAdminDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _phone = $v.phone;
      _fullName = $v.fullName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AddAdminDto other) {
    _$v = other as _$AddAdminDto;
  }

  @override
  void update(void Function(AddAdminDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AddAdminDto build() => _build();

  _$AddAdminDto _build() {
    final _$result =
        _$v ??
        _$AddAdminDto._(
          phone: BuiltValueNullFieldError.checkNotNull(
            phone,
            r'AddAdminDto',
            'phone',
          ),
          fullName: BuiltValueNullFieldError.checkNotNull(
            fullName,
            r'AddAdminDto',
            'fullName',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
