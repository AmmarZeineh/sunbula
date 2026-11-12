// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mosque_overview_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MosqueOverviewDto extends MosqueOverviewDto {
  @override
  final String month;
  @override
  final BuiltList<MosqueOverviewDtoCirclesInner> circles;

  factory _$MosqueOverviewDto([
    void Function(MosqueOverviewDtoBuilder)? updates,
  ]) => (MosqueOverviewDtoBuilder()..update(updates))._build();

  _$MosqueOverviewDto._({required this.month, required this.circles})
    : super._();
  @override
  MosqueOverviewDto rebuild(void Function(MosqueOverviewDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MosqueOverviewDtoBuilder toBuilder() =>
      MosqueOverviewDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MosqueOverviewDto &&
        month == other.month &&
        circles == other.circles;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jc(_$hash, circles.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MosqueOverviewDto')
          ..add('month', month)
          ..add('circles', circles))
        .toString();
  }
}

class MosqueOverviewDtoBuilder
    implements Builder<MosqueOverviewDto, MosqueOverviewDtoBuilder> {
  _$MosqueOverviewDto? _$v;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

  ListBuilder<MosqueOverviewDtoCirclesInner>? _circles;
  ListBuilder<MosqueOverviewDtoCirclesInner> get circles =>
      _$this._circles ??= ListBuilder<MosqueOverviewDtoCirclesInner>();
  set circles(ListBuilder<MosqueOverviewDtoCirclesInner>? circles) =>
      _$this._circles = circles;

  MosqueOverviewDtoBuilder() {
    MosqueOverviewDto._defaults(this);
  }

  MosqueOverviewDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _month = $v.month;
      _circles = $v.circles.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MosqueOverviewDto other) {
    _$v = other as _$MosqueOverviewDto;
  }

  @override
  void update(void Function(MosqueOverviewDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MosqueOverviewDto build() => _build();

  _$MosqueOverviewDto _build() {
    _$MosqueOverviewDto _$result;
    try {
      _$result =
          _$v ??
          _$MosqueOverviewDto._(
            month: BuiltValueNullFieldError.checkNotNull(
              month,
              r'MosqueOverviewDto',
              'month',
            ),
            circles: circles.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'circles';
        circles.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'MosqueOverviewDto',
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
