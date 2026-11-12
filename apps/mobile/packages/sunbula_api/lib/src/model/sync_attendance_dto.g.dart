// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_attendance_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SyncAttendanceDto extends SyncAttendanceDto {
  @override
  final BuiltList<SyncAttendanceDtoRecordsInner> records;

  factory _$SyncAttendanceDto([
    void Function(SyncAttendanceDtoBuilder)? updates,
  ]) => (SyncAttendanceDtoBuilder()..update(updates))._build();

  _$SyncAttendanceDto._({required this.records}) : super._();
  @override
  SyncAttendanceDto rebuild(void Function(SyncAttendanceDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SyncAttendanceDtoBuilder toBuilder() =>
      SyncAttendanceDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SyncAttendanceDto && records == other.records;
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
      r'SyncAttendanceDto',
    )..add('records', records)).toString();
  }
}

class SyncAttendanceDtoBuilder
    implements Builder<SyncAttendanceDto, SyncAttendanceDtoBuilder> {
  _$SyncAttendanceDto? _$v;

  ListBuilder<SyncAttendanceDtoRecordsInner>? _records;
  ListBuilder<SyncAttendanceDtoRecordsInner> get records =>
      _$this._records ??= ListBuilder<SyncAttendanceDtoRecordsInner>();
  set records(ListBuilder<SyncAttendanceDtoRecordsInner>? records) =>
      _$this._records = records;

  SyncAttendanceDtoBuilder() {
    SyncAttendanceDto._defaults(this);
  }

  SyncAttendanceDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _records = $v.records.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SyncAttendanceDto other) {
    _$v = other as _$SyncAttendanceDto;
  }

  @override
  void update(void Function(SyncAttendanceDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SyncAttendanceDto build() => _build();

  _$SyncAttendanceDto _build() {
    _$SyncAttendanceDto _$result;
    try {
      _$result = _$v ?? _$SyncAttendanceDto._(records: records.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'records';
        records.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'SyncAttendanceDto',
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
