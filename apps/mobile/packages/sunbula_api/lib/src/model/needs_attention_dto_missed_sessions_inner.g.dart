// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'needs_attention_dto_missed_sessions_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NeedsAttentionDtoMissedSessionsInner
    extends NeedsAttentionDtoMissedSessionsInner {
  @override
  final String circleId;
  @override
  final String name;
  @override
  final String date;

  factory _$NeedsAttentionDtoMissedSessionsInner([
    void Function(NeedsAttentionDtoMissedSessionsInnerBuilder)? updates,
  ]) =>
      (NeedsAttentionDtoMissedSessionsInnerBuilder()..update(updates))._build();

  _$NeedsAttentionDtoMissedSessionsInner._({
    required this.circleId,
    required this.name,
    required this.date,
  }) : super._();
  @override
  NeedsAttentionDtoMissedSessionsInner rebuild(
    void Function(NeedsAttentionDtoMissedSessionsInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  NeedsAttentionDtoMissedSessionsInnerBuilder toBuilder() =>
      NeedsAttentionDtoMissedSessionsInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NeedsAttentionDtoMissedSessionsInner &&
        circleId == other.circleId &&
        name == other.name &&
        date == other.date;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, circleId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NeedsAttentionDtoMissedSessionsInner')
          ..add('circleId', circleId)
          ..add('name', name)
          ..add('date', date))
        .toString();
  }
}

class NeedsAttentionDtoMissedSessionsInnerBuilder
    implements
        Builder<
          NeedsAttentionDtoMissedSessionsInner,
          NeedsAttentionDtoMissedSessionsInnerBuilder
        > {
  _$NeedsAttentionDtoMissedSessionsInner? _$v;

  String? _circleId;
  String? get circleId => _$this._circleId;
  set circleId(String? circleId) => _$this._circleId = circleId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _date;
  String? get date => _$this._date;
  set date(String? date) => _$this._date = date;

  NeedsAttentionDtoMissedSessionsInnerBuilder() {
    NeedsAttentionDtoMissedSessionsInner._defaults(this);
  }

  NeedsAttentionDtoMissedSessionsInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _circleId = $v.circleId;
      _name = $v.name;
      _date = $v.date;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NeedsAttentionDtoMissedSessionsInner other) {
    _$v = other as _$NeedsAttentionDtoMissedSessionsInner;
  }

  @override
  void update(
    void Function(NeedsAttentionDtoMissedSessionsInnerBuilder)? updates,
  ) {
    if (updates != null) updates(this);
  }

  @override
  NeedsAttentionDtoMissedSessionsInner build() => _build();

  _$NeedsAttentionDtoMissedSessionsInner _build() {
    final _$result =
        _$v ??
        _$NeedsAttentionDtoMissedSessionsInner._(
          circleId: BuiltValueNullFieldError.checkNotNull(
            circleId,
            r'NeedsAttentionDtoMissedSessionsInner',
            'circleId',
          ),
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'NeedsAttentionDtoMissedSessionsInner',
            'name',
          ),
          date: BuiltValueNullFieldError.checkNotNull(
            date,
            r'NeedsAttentionDtoMissedSessionsInner',
            'date',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
