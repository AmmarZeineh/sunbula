// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_circle_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UpdateCircleDto extends UpdateCircleDto {
  @override
  final String? name;
  @override
  final BuiltList<int>? scheduleDays;

  factory _$UpdateCircleDto([void Function(UpdateCircleDtoBuilder)? updates]) =>
      (UpdateCircleDtoBuilder()..update(updates))._build();

  _$UpdateCircleDto._({this.name, this.scheduleDays}) : super._();
  @override
  UpdateCircleDto rebuild(void Function(UpdateCircleDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UpdateCircleDtoBuilder toBuilder() => UpdateCircleDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UpdateCircleDto &&
        name == other.name &&
        scheduleDays == other.scheduleDays;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, scheduleDays.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UpdateCircleDto')
          ..add('name', name)
          ..add('scheduleDays', scheduleDays))
        .toString();
  }
}

class UpdateCircleDtoBuilder
    implements Builder<UpdateCircleDto, UpdateCircleDtoBuilder> {
  _$UpdateCircleDto? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  ListBuilder<int>? _scheduleDays;
  ListBuilder<int> get scheduleDays =>
      _$this._scheduleDays ??= ListBuilder<int>();
  set scheduleDays(ListBuilder<int>? scheduleDays) =>
      _$this._scheduleDays = scheduleDays;

  UpdateCircleDtoBuilder() {
    UpdateCircleDto._defaults(this);
  }

  UpdateCircleDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _scheduleDays = $v.scheduleDays?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UpdateCircleDto other) {
    _$v = other as _$UpdateCircleDto;
  }

  @override
  void update(void Function(UpdateCircleDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UpdateCircleDto build() => _build();

  _$UpdateCircleDto _build() {
    _$UpdateCircleDto _$result;
    try {
      _$result =
          _$v ??
          _$UpdateCircleDto._(name: name, scheduleDays: _scheduleDays?.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'scheduleDays';
        _scheduleDays?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'UpdateCircleDto',
          _$failedField,
          e.toString(),
        );
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
