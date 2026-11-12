// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_paper_history_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CreatePaperHistoryDto extends CreatePaperHistoryDto {
  @override
  final BuiltList<CreatePaperHistoryDtoEntriesInner> entries;

  factory _$CreatePaperHistoryDto([
    void Function(CreatePaperHistoryDtoBuilder)? updates,
  ]) => (CreatePaperHistoryDtoBuilder()..update(updates))._build();

  _$CreatePaperHistoryDto._({required this.entries}) : super._();
  @override
  CreatePaperHistoryDto rebuild(
    void Function(CreatePaperHistoryDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  CreatePaperHistoryDtoBuilder toBuilder() =>
      CreatePaperHistoryDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CreatePaperHistoryDto && entries == other.entries;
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
      r'CreatePaperHistoryDto',
    )..add('entries', entries)).toString();
  }
}

class CreatePaperHistoryDtoBuilder
    implements Builder<CreatePaperHistoryDto, CreatePaperHistoryDtoBuilder> {
  _$CreatePaperHistoryDto? _$v;

  ListBuilder<CreatePaperHistoryDtoEntriesInner>? _entries;
  ListBuilder<CreatePaperHistoryDtoEntriesInner> get entries =>
      _$this._entries ??= ListBuilder<CreatePaperHistoryDtoEntriesInner>();
  set entries(ListBuilder<CreatePaperHistoryDtoEntriesInner>? entries) =>
      _$this._entries = entries;

  CreatePaperHistoryDtoBuilder() {
    CreatePaperHistoryDto._defaults(this);
  }

  CreatePaperHistoryDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _entries = $v.entries.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CreatePaperHistoryDto other) {
    _$v = other as _$CreatePaperHistoryDto;
  }

  @override
  void update(void Function(CreatePaperHistoryDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CreatePaperHistoryDto build() => _build();

  _$CreatePaperHistoryDto _build() {
    _$CreatePaperHistoryDto _$result;
    try {
      _$result = _$v ?? _$CreatePaperHistoryDto._(entries: entries.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'entries';
        entries.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'CreatePaperHistoryDto',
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
