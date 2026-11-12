// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recitation_page_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RecitationPageDto extends RecitationPageDto {
  @override
  final BuiltList<RecitationDto> items;
  @override
  final String? nextCursor;

  factory _$RecitationPageDto([
    void Function(RecitationPageDtoBuilder)? updates,
  ]) => (RecitationPageDtoBuilder()..update(updates))._build();

  _$RecitationPageDto._({required this.items, this.nextCursor}) : super._();
  @override
  RecitationPageDto rebuild(void Function(RecitationPageDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecitationPageDtoBuilder toBuilder() =>
      RecitationPageDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecitationPageDto &&
        items == other.items &&
        nextCursor == other.nextCursor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, nextCursor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecitationPageDto')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class RecitationPageDtoBuilder
    implements Builder<RecitationPageDto, RecitationPageDtoBuilder> {
  _$RecitationPageDto? _$v;

  ListBuilder<RecitationDto>? _items;
  ListBuilder<RecitationDto> get items =>
      _$this._items ??= ListBuilder<RecitationDto>();
  set items(ListBuilder<RecitationDto>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  RecitationPageDtoBuilder() {
    RecitationPageDto._defaults(this);
  }

  RecitationPageDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecitationPageDto other) {
    _$v = other as _$RecitationPageDto;
  }

  @override
  void update(void Function(RecitationPageDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecitationPageDto build() => _build();

  _$RecitationPageDto _build() {
    _$RecitationPageDto _$result;
    try {
      _$result =
          _$v ??
          _$RecitationPageDto._(items: items.build(), nextCursor: nextCursor);
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'RecitationPageDto',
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
