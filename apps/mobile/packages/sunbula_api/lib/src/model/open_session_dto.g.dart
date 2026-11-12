// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'open_session_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OpenSessionDto extends OpenSessionDto {
  @override
  final String? date;

  factory _$OpenSessionDto([void Function(OpenSessionDtoBuilder)? updates]) =>
      (OpenSessionDtoBuilder()..update(updates))._build();

  _$OpenSessionDto._({this.date}) : super._();
  @override
  OpenSessionDto rebuild(void Function(OpenSessionDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OpenSessionDtoBuilder toBuilder() => OpenSessionDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OpenSessionDto && date == other.date;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'OpenSessionDto',
    )..add('date', date)).toString();
  }
}

class OpenSessionDtoBuilder
    implements Builder<OpenSessionDto, OpenSessionDtoBuilder> {
  _$OpenSessionDto? _$v;

  String? _date;
  String? get date => _$this._date;
  set date(String? date) => _$this._date = date;

  OpenSessionDtoBuilder() {
    OpenSessionDto._defaults(this);
  }

  OpenSessionDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _date = $v.date;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OpenSessionDto other) {
    _$v = other as _$OpenSessionDto;
  }

  @override
  void update(void Function(OpenSessionDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OpenSessionDto build() => _build();

  _$OpenSessionDto _build() {
    final _$result = _$v ?? _$OpenSessionDto._(date: date);
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
