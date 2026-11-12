// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_detail_dto_guardians_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StudentDetailDtoGuardiansInner extends StudentDetailDtoGuardiansInner {
  @override
  final String accountId;
  @override
  final String phone;
  @override
  final String? name;
  @override
  final String addedAt;

  factory _$StudentDetailDtoGuardiansInner([
    void Function(StudentDetailDtoGuardiansInnerBuilder)? updates,
  ]) => (StudentDetailDtoGuardiansInnerBuilder()..update(updates))._build();

  _$StudentDetailDtoGuardiansInner._({
    required this.accountId,
    required this.phone,
    this.name,
    required this.addedAt,
  }) : super._();
  @override
  StudentDetailDtoGuardiansInner rebuild(
    void Function(StudentDetailDtoGuardiansInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  StudentDetailDtoGuardiansInnerBuilder toBuilder() =>
      StudentDetailDtoGuardiansInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StudentDetailDtoGuardiansInner &&
        accountId == other.accountId &&
        phone == other.phone &&
        name == other.name &&
        addedAt == other.addedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accountId.hashCode);
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, addedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StudentDetailDtoGuardiansInner')
          ..add('accountId', accountId)
          ..add('phone', phone)
          ..add('name', name)
          ..add('addedAt', addedAt))
        .toString();
  }
}

class StudentDetailDtoGuardiansInnerBuilder
    implements
        Builder<
          StudentDetailDtoGuardiansInner,
          StudentDetailDtoGuardiansInnerBuilder
        > {
  _$StudentDetailDtoGuardiansInner? _$v;

  String? _accountId;
  String? get accountId => _$this._accountId;
  set accountId(String? accountId) => _$this._accountId = accountId;

  String? _phone;
  String? get phone => _$this._phone;
  set phone(String? phone) => _$this._phone = phone;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _addedAt;
  String? get addedAt => _$this._addedAt;
  set addedAt(String? addedAt) => _$this._addedAt = addedAt;

  StudentDetailDtoGuardiansInnerBuilder() {
    StudentDetailDtoGuardiansInner._defaults(this);
  }

  StudentDetailDtoGuardiansInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accountId = $v.accountId;
      _phone = $v.phone;
      _name = $v.name;
      _addedAt = $v.addedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StudentDetailDtoGuardiansInner other) {
    _$v = other as _$StudentDetailDtoGuardiansInner;
  }

  @override
  void update(void Function(StudentDetailDtoGuardiansInnerBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StudentDetailDtoGuardiansInner build() => _build();

  _$StudentDetailDtoGuardiansInner _build() {
    final _$result =
        _$v ??
        _$StudentDetailDtoGuardiansInner._(
          accountId: BuiltValueNullFieldError.checkNotNull(
            accountId,
            r'StudentDetailDtoGuardiansInner',
            'accountId',
          ),
          phone: BuiltValueNullFieldError.checkNotNull(
            phone,
            r'StudentDetailDtoGuardiansInner',
            'phone',
          ),
          name: name,
          addedAt: BuiltValueNullFieldError.checkNotNull(
            addedAt,
            r'StudentDetailDtoGuardiansInner',
            'addedAt',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
