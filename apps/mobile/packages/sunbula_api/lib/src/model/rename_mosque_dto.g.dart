// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rename_mosque_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RenameMosqueDto extends RenameMosqueDto {
  @override
  final String name;

  factory _$RenameMosqueDto([void Function(RenameMosqueDtoBuilder)? updates]) =>
      (RenameMosqueDtoBuilder()..update(updates))._build();

  _$RenameMosqueDto._({required this.name}) : super._();
  @override
  RenameMosqueDto rebuild(void Function(RenameMosqueDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RenameMosqueDtoBuilder toBuilder() => RenameMosqueDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RenameMosqueDto && name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'RenameMosqueDto',
    )..add('name', name)).toString();
  }
}

class RenameMosqueDtoBuilder
    implements Builder<RenameMosqueDto, RenameMosqueDtoBuilder> {
  _$RenameMosqueDto? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  RenameMosqueDtoBuilder() {
    RenameMosqueDto._defaults(this);
  }

  RenameMosqueDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RenameMosqueDto other) {
    _$v = other as _$RenameMosqueDto;
  }

  @override
  void update(void Function(RenameMosqueDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RenameMosqueDto build() => _build();

  _$RenameMosqueDto _build() {
    final _$result =
        _$v ??
        _$RenameMosqueDto._(
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'RenameMosqueDto',
            'name',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
