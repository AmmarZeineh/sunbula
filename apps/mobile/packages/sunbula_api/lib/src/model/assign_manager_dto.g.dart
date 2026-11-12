// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assign_manager_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssignManagerDto extends AssignManagerDto {
  @override
  final String managerPhone;
  @override
  final String managerName;

  factory _$AssignManagerDto([
    void Function(AssignManagerDtoBuilder)? updates,
  ]) => (AssignManagerDtoBuilder()..update(updates))._build();

  _$AssignManagerDto._({required this.managerPhone, required this.managerName})
    : super._();
  @override
  AssignManagerDto rebuild(void Function(AssignManagerDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssignManagerDtoBuilder toBuilder() =>
      AssignManagerDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssignManagerDto &&
        managerPhone == other.managerPhone &&
        managerName == other.managerName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, managerPhone.hashCode);
    _$hash = $jc(_$hash, managerName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssignManagerDto')
          ..add('managerPhone', managerPhone)
          ..add('managerName', managerName))
        .toString();
  }
}

class AssignManagerDtoBuilder
    implements Builder<AssignManagerDto, AssignManagerDtoBuilder> {
  _$AssignManagerDto? _$v;

  String? _managerPhone;
  String? get managerPhone => _$this._managerPhone;
  set managerPhone(String? managerPhone) => _$this._managerPhone = managerPhone;

  String? _managerName;
  String? get managerName => _$this._managerName;
  set managerName(String? managerName) => _$this._managerName = managerName;

  AssignManagerDtoBuilder() {
    AssignManagerDto._defaults(this);
  }

  AssignManagerDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _managerPhone = $v.managerPhone;
      _managerName = $v.managerName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssignManagerDto other) {
    _$v = other as _$AssignManagerDto;
  }

  @override
  void update(void Function(AssignManagerDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssignManagerDto build() => _build();

  _$AssignManagerDto _build() {
    final _$result =
        _$v ??
        _$AssignManagerDto._(
          managerPhone: BuiltValueNullFieldError.checkNotNull(
            managerPhone,
            r'AssignManagerDto',
            'managerPhone',
          ),
          managerName: BuiltValueNullFieldError.checkNotNull(
            managerName,
            r'AssignManagerDto',
            'managerName',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
