// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_me_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UpdateMeDto extends UpdateMeDto {
  @override
  final String fullName;

  factory _$UpdateMeDto([void Function(UpdateMeDtoBuilder)? updates]) =>
      (UpdateMeDtoBuilder()..update(updates))._build();

  _$UpdateMeDto._({required this.fullName}) : super._();
  @override
  UpdateMeDto rebuild(void Function(UpdateMeDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UpdateMeDtoBuilder toBuilder() => UpdateMeDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UpdateMeDto && fullName == other.fullName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, fullName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'UpdateMeDto',
    )..add('fullName', fullName)).toString();
  }
}

class UpdateMeDtoBuilder implements Builder<UpdateMeDto, UpdateMeDtoBuilder> {
  _$UpdateMeDto? _$v;

  String? _fullName;
  String? get fullName => _$this._fullName;
  set fullName(String? fullName) => _$this._fullName = fullName;

  UpdateMeDtoBuilder() {
    UpdateMeDto._defaults(this);
  }

  UpdateMeDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _fullName = $v.fullName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UpdateMeDto other) {
    _$v = other as _$UpdateMeDto;
  }

  @override
  void update(void Function(UpdateMeDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UpdateMeDto build() => _build();

  _$UpdateMeDto _build() {
    final _$result =
        _$v ??
        _$UpdateMeDto._(
          fullName: BuiltValueNullFieldError.checkNotNull(
            fullName,
            r'UpdateMeDto',
            'fullName',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
