// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_circle_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CreateCircleDto extends CreateCircleDto {
  @override
  final String name;
  @override
  final String teacherPhone;
  @override
  final String teacherName;
  @override
  final BuiltList<int> scheduleDays;

  factory _$CreateCircleDto([void Function(CreateCircleDtoBuilder)? updates]) =>
      (CreateCircleDtoBuilder()..update(updates))._build();

  _$CreateCircleDto._({
    required this.name,
    required this.teacherPhone,
    required this.teacherName,
    required this.scheduleDays,
  }) : super._();
  @override
  CreateCircleDto rebuild(void Function(CreateCircleDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CreateCircleDtoBuilder toBuilder() => CreateCircleDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CreateCircleDto &&
        name == other.name &&
        teacherPhone == other.teacherPhone &&
        teacherName == other.teacherName &&
        scheduleDays == other.scheduleDays;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, teacherPhone.hashCode);
    _$hash = $jc(_$hash, teacherName.hashCode);
    _$hash = $jc(_$hash, scheduleDays.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CreateCircleDto')
          ..add('name', name)
          ..add('teacherPhone', teacherPhone)
          ..add('teacherName', teacherName)
          ..add('scheduleDays', scheduleDays))
        .toString();
  }
}

class CreateCircleDtoBuilder
    implements Builder<CreateCircleDto, CreateCircleDtoBuilder> {
  _$CreateCircleDto? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _teacherPhone;
  String? get teacherPhone => _$this._teacherPhone;
  set teacherPhone(String? teacherPhone) => _$this._teacherPhone = teacherPhone;

  String? _teacherName;
  String? get teacherName => _$this._teacherName;
  set teacherName(String? teacherName) => _$this._teacherName = teacherName;

  ListBuilder<int>? _scheduleDays;
  ListBuilder<int> get scheduleDays =>
      _$this._scheduleDays ??= ListBuilder<int>();
  set scheduleDays(ListBuilder<int>? scheduleDays) =>
      _$this._scheduleDays = scheduleDays;

  CreateCircleDtoBuilder() {
    CreateCircleDto._defaults(this);
  }

  CreateCircleDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _teacherPhone = $v.teacherPhone;
      _teacherName = $v.teacherName;
      _scheduleDays = $v.scheduleDays.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CreateCircleDto other) {
    _$v = other as _$CreateCircleDto;
  }

  @override
  void update(void Function(CreateCircleDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CreateCircleDto build() => _build();

  _$CreateCircleDto _build() {
    _$CreateCircleDto _$result;
    try {
      _$result =
          _$v ??
          _$CreateCircleDto._(
            name: BuiltValueNullFieldError.checkNotNull(
              name,
              r'CreateCircleDto',
              'name',
            ),
            teacherPhone: BuiltValueNullFieldError.checkNotNull(
              teacherPhone,
              r'CreateCircleDto',
              'teacherPhone',
            ),
            teacherName: BuiltValueNullFieldError.checkNotNull(
              teacherName,
              r'CreateCircleDto',
              'teacherName',
            ),
            scheduleDays: scheduleDays.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'scheduleDays';
        scheduleDays.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'CreateCircleDto',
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
