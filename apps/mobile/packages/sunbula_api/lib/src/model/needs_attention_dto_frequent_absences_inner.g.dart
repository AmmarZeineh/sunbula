// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'needs_attention_dto_frequent_absences_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NeedsAttentionDtoFrequentAbsencesInner
    extends NeedsAttentionDtoFrequentAbsencesInner {
  @override
  final String studentId;
  @override
  final String name;
  @override
  final String circleName;
  @override
  final int absences;

  factory _$NeedsAttentionDtoFrequentAbsencesInner([
    void Function(NeedsAttentionDtoFrequentAbsencesInnerBuilder)? updates,
  ]) => (NeedsAttentionDtoFrequentAbsencesInnerBuilder()..update(updates))
      ._build();

  _$NeedsAttentionDtoFrequentAbsencesInner._({
    required this.studentId,
    required this.name,
    required this.circleName,
    required this.absences,
  }) : super._();
  @override
  NeedsAttentionDtoFrequentAbsencesInner rebuild(
    void Function(NeedsAttentionDtoFrequentAbsencesInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  NeedsAttentionDtoFrequentAbsencesInnerBuilder toBuilder() =>
      NeedsAttentionDtoFrequentAbsencesInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NeedsAttentionDtoFrequentAbsencesInner &&
        studentId == other.studentId &&
        name == other.name &&
        circleName == other.circleName &&
        absences == other.absences;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, circleName.hashCode);
    _$hash = $jc(_$hash, absences.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
            r'NeedsAttentionDtoFrequentAbsencesInner',
          )
          ..add('studentId', studentId)
          ..add('name', name)
          ..add('circleName', circleName)
          ..add('absences', absences))
        .toString();
  }
}

class NeedsAttentionDtoFrequentAbsencesInnerBuilder
    implements
        Builder<
          NeedsAttentionDtoFrequentAbsencesInner,
          NeedsAttentionDtoFrequentAbsencesInnerBuilder
        > {
  _$NeedsAttentionDtoFrequentAbsencesInner? _$v;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _circleName;
  String? get circleName => _$this._circleName;
  set circleName(String? circleName) => _$this._circleName = circleName;

  int? _absences;
  int? get absences => _$this._absences;
  set absences(int? absences) => _$this._absences = absences;

  NeedsAttentionDtoFrequentAbsencesInnerBuilder() {
    NeedsAttentionDtoFrequentAbsencesInner._defaults(this);
  }

  NeedsAttentionDtoFrequentAbsencesInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _studentId = $v.studentId;
      _name = $v.name;
      _circleName = $v.circleName;
      _absences = $v.absences;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NeedsAttentionDtoFrequentAbsencesInner other) {
    _$v = other as _$NeedsAttentionDtoFrequentAbsencesInner;
  }

  @override
  void update(
    void Function(NeedsAttentionDtoFrequentAbsencesInnerBuilder)? updates,
  ) {
    if (updates != null) updates(this);
  }

  @override
  NeedsAttentionDtoFrequentAbsencesInner build() => _build();

  _$NeedsAttentionDtoFrequentAbsencesInner _build() {
    final _$result =
        _$v ??
        _$NeedsAttentionDtoFrequentAbsencesInner._(
          studentId: BuiltValueNullFieldError.checkNotNull(
            studentId,
            r'NeedsAttentionDtoFrequentAbsencesInner',
            'studentId',
          ),
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'NeedsAttentionDtoFrequentAbsencesInner',
            'name',
          ),
          circleName: BuiltValueNullFieldError.checkNotNull(
            circleName,
            r'NeedsAttentionDtoFrequentAbsencesInner',
            'circleName',
          ),
          absences: BuiltValueNullFieldError.checkNotNull(
            absences,
            r'NeedsAttentionDtoFrequentAbsencesInner',
            'absences',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
