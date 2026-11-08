// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_paper_history_response_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CreatePaperHistoryResponseDto extends CreatePaperHistoryResponseDto {
  @override
  final BuiltList<PaperHistoryEntryDto> entries;

  factory _$CreatePaperHistoryResponseDto([
    void Function(CreatePaperHistoryResponseDtoBuilder)? updates,
  ]) => (CreatePaperHistoryResponseDtoBuilder()..update(updates))._build();

  _$CreatePaperHistoryResponseDto._({required this.entries}) : super._();
  @override
  CreatePaperHistoryResponseDto rebuild(
    void Function(CreatePaperHistoryResponseDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  CreatePaperHistoryResponseDtoBuilder toBuilder() =>
      CreatePaperHistoryResponseDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CreatePaperHistoryResponseDto && entries == other.entries;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, entries.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'CreatePaperHistoryResponseDto',
    )..add('entries', entries)).toString();
  }
}

class CreatePaperHistoryResponseDtoBuilder
    implements
        Builder<
          CreatePaperHistoryResponseDto,
          CreatePaperHistoryResponseDtoBuilder
        > {
  _$CreatePaperHistoryResponseDto? _$v;

  ListBuilder<PaperHistoryEntryDto>? _entries;
  ListBuilder<PaperHistoryEntryDto> get entries =>
      _$this._entries ??= ListBuilder<PaperHistoryEntryDto>();
  set entries(ListBuilder<PaperHistoryEntryDto>? entries) =>
      _$this._entries = entries;

  CreatePaperHistoryResponseDtoBuilder() {
    CreatePaperHistoryResponseDto._defaults(this);
  }

  CreatePaperHistoryResponseDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _entries = $v.entries.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CreatePaperHistoryResponseDto other) {
    _$v = other as _$CreatePaperHistoryResponseDto;
  }

  @override
  void update(void Function(CreatePaperHistoryResponseDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CreatePaperHistoryResponseDto build() => _build();

  _$CreatePaperHistoryResponseDto _build() {
    _$CreatePaperHistoryResponseDto _$result;
    try {
      _$result =
          _$v ?? _$CreatePaperHistoryResponseDto._(entries: entries.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'entries';
        entries.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'CreatePaperHistoryResponseDto',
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
