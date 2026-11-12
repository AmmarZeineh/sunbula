// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminDto extends AdminDto {
  @override
  final String accountId;
  @override
  final String phone;
  @override
  final String? fullName;
  @override
  final bool hasPassword;
  @override
  final bool isOwner;

  factory _$AdminDto([void Function(AdminDtoBuilder)? updates]) =>
      (AdminDtoBuilder()..update(updates))._build();

  _$AdminDto._({
    required this.accountId,
    required this.phone,
    this.fullName,
    required this.hasPassword,
    required this.isOwner,
  }) : super._();
  @override
  AdminDto rebuild(void Function(AdminDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminDtoBuilder toBuilder() => AdminDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminDto &&
        accountId == other.accountId &&
        phone == other.phone &&
        fullName == other.fullName &&
        hasPassword == other.hasPassword &&
        isOwner == other.isOwner;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accountId.hashCode);
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, fullName.hashCode);
    _$hash = $jc(_$hash, hasPassword.hashCode);
    _$hash = $jc(_$hash, isOwner.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminDto')
          ..add('accountId', accountId)
          ..add('phone', phone)
          ..add('fullName', fullName)
          ..add('hasPassword', hasPassword)
          ..add('isOwner', isOwner))
        .toString();
  }
}

class AdminDtoBuilder implements Builder<AdminDto, AdminDtoBuilder> {
  _$AdminDto? _$v;

  String? _accountId;
  String? get accountId => _$this._accountId;
  set accountId(String? accountId) => _$this._accountId = accountId;

  String? _phone;
  String? get phone => _$this._phone;
  set phone(String? phone) => _$this._phone = phone;

  String? _fullName;
  String? get fullName => _$this._fullName;
  set fullName(String? fullName) => _$this._fullName = fullName;

  bool? _hasPassword;
  bool? get hasPassword => _$this._hasPassword;
  set hasPassword(bool? hasPassword) => _$this._hasPassword = hasPassword;

  bool? _isOwner;
  bool? get isOwner => _$this._isOwner;
  set isOwner(bool? isOwner) => _$this._isOwner = isOwner;

  AdminDtoBuilder() {
    AdminDto._defaults(this);
  }

  AdminDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accountId = $v.accountId;
      _phone = $v.phone;
      _fullName = $v.fullName;
      _hasPassword = $v.hasPassword;
      _isOwner = $v.isOwner;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminDto other) {
    _$v = other as _$AdminDto;
  }

  @override
  void update(void Function(AdminDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminDto build() => _build();

  _$AdminDto _build() {
    final _$result =
        _$v ??
        _$AdminDto._(
          accountId: BuiltValueNullFieldError.checkNotNull(
            accountId,
            r'AdminDto',
            'accountId',
          ),
          phone: BuiltValueNullFieldError.checkNotNull(
            phone,
            r'AdminDto',
            'phone',
          ),
          fullName: fullName,
          hasPassword: BuiltValueNullFieldError.checkNotNull(
            hasPassword,
            r'AdminDto',
            'hasPassword',
          ),
          isOwner: BuiltValueNullFieldError.checkNotNull(
            isOwner,
            r'AdminDto',
            'isOwner',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
