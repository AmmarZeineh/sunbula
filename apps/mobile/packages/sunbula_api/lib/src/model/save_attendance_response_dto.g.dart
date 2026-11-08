// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_attendance_response_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SaveAttendanceResponseDto extends SaveAttendanceResponseDto {
  @override
  final BuiltList<SaveAttendanceResponseDtoRecordsInner> records;

  factory _$SaveAttendanceResponseDto([
    void Function(SaveAttendanceResponseDtoBuilder)? updates,
  ]) => (SaveAttendanceResponseDtoBuilder()..update(updates))._build();

  _$SaveAttendanceResponseDto._({required this.records}) : super._();
  @override
  SaveAttendanceResponseDto rebuild(
    void Function(SaveAttendanceResponseDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  SaveAttendanceResponseDtoBuilder toBuilder() =>
      SaveAttendanceResponseDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SaveAttendanceResponseDto && records == other.records;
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
      r'SaveAttendanceResponseDto',
    )..add('records', records)).toString();
  }
}

class SaveAttendanceResponseDtoBuilder
    implements
        Builder<SaveAttendanceResponseDto, SaveAttendanceResponseDtoBuilder> {
  _$SaveAttendanceResponseDto? _$v;

  ListBuilder<SaveAttendanceResponseDtoRecordsInner>? _records;
  ListBuilder<SaveAttendanceResponseDtoRecordsInner> get records =>
      _$this._records ??= ListBuilder<SaveAttendanceResponseDtoRecordsInner>();
  set records(ListBuilder<SaveAttendanceResponseDtoRecordsInner>? records) =>
      _$this._records = records;

  SaveAttendanceResponseDtoBuilder() {
    SaveAttendanceResponseDto._defaults(this);
  }

  SaveAttendanceResponseDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _records = $v.records.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SaveAttendanceResponseDto other) {
    _$v = other as _$SaveAttendanceResponseDto;
  }

  @override
  void update(void Function(SaveAttendanceResponseDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SaveAttendanceResponseDto build() => _build();

  _$SaveAttendanceResponseDto _build() {
    _$SaveAttendanceResponseDto _$result;
    try {
      _$result = _$v ?? _$SaveAttendanceResponseDto._(records: records.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'records';
        records.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'SaveAttendanceResponseDto',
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
