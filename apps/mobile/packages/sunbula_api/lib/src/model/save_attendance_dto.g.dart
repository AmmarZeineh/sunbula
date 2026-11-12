// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_attendance_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SaveAttendanceDto extends SaveAttendanceDto {
  @override
  final BuiltList<SaveAttendanceDtoRecordsInner> records;

  factory _$SaveAttendanceDto([
    void Function(SaveAttendanceDtoBuilder)? updates,
  ]) => (SaveAttendanceDtoBuilder()..update(updates))._build();

  _$SaveAttendanceDto._({required this.records}) : super._();
  @override
  SaveAttendanceDto rebuild(void Function(SaveAttendanceDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SaveAttendanceDtoBuilder toBuilder() =>
      SaveAttendanceDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SaveAttendanceDto && records == other.records;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, records.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'SaveAttendanceDto',
    )..add('records', records)).toString();
  }
}

class SaveAttendanceDtoBuilder
    implements Builder<SaveAttendanceDto, SaveAttendanceDtoBuilder> {
  _$SaveAttendanceDto? _$v;

  ListBuilder<SaveAttendanceDtoRecordsInner>? _records;
  ListBuilder<SaveAttendanceDtoRecordsInner> get records =>
      _$this._records ??= ListBuilder<SaveAttendanceDtoRecordsInner>();
  set records(ListBuilder<SaveAttendanceDtoRecordsInner>? records) =>
      _$this._records = records;

  SaveAttendanceDtoBuilder() {
    SaveAttendanceDto._defaults(this);
  }

  SaveAttendanceDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _records = $v.records.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SaveAttendanceDto other) {
    _$v = other as _$SaveAttendanceDto;
  }

  @override
  void update(void Function(SaveAttendanceDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SaveAttendanceDto build() => _build();

  _$SaveAttendanceDto _build() {
    _$SaveAttendanceDto _$result;
    try {
      _$result = _$v ?? _$SaveAttendanceDto._(records: records.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'records';
        records.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'SaveAttendanceDto',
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
