// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'needs_attention_dto_students_without_recitation_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NeedsAttentionDtoStudentsWithoutRecitationInner
    extends NeedsAttentionDtoStudentsWithoutRecitationInner {
  @override
  final String studentId;
  @override
  final String name;
  @override
  final String circleName;
  @override
  final String? lastRecitationAt;

  factory _$NeedsAttentionDtoStudentsWithoutRecitationInner([
    void Function(NeedsAttentionDtoStudentsWithoutRecitationInnerBuilder)?
    updates,
  ]) =>
      (NeedsAttentionDtoStudentsWithoutRecitationInnerBuilder()
            ..update(updates))
          ._build();

  _$NeedsAttentionDtoStudentsWithoutRecitationInner._({
    required this.studentId,
    required this.name,
    required this.circleName,
    this.lastRecitationAt,
  }) : super._();
  @override
  NeedsAttentionDtoStudentsWithoutRecitationInner rebuild(
    void Function(NeedsAttentionDtoStudentsWithoutRecitationInnerBuilder)
    updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  NeedsAttentionDtoStudentsWithoutRecitationInnerBuilder toBuilder() =>
      NeedsAttentionDtoStudentsWithoutRecitationInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NeedsAttentionDtoStudentsWithoutRecitationInner &&
        studentId == other.studentId &&
        name == other.name &&
        circleName == other.circleName &&
        lastRecitationAt == other.lastRecitationAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, circleName.hashCode);
    _$hash = $jc(_$hash, lastRecitationAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
            r'NeedsAttentionDtoStudentsWithoutRecitationInner',
          )
          ..add('studentId', studentId)
          ..add('name', name)
          ..add('circleName', circleName)
          ..add('lastRecitationAt', lastRecitationAt))
        .toString();
  }
}

class NeedsAttentionDtoStudentsWithoutRecitationInnerBuilder
    implements
        Builder<
          NeedsAttentionDtoStudentsWithoutRecitationInner,
          NeedsAttentionDtoStudentsWithoutRecitationInnerBuilder
        > {
  _$NeedsAttentionDtoStudentsWithoutRecitationInner? _$v;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _circleName;
  String? get circleName => _$this._circleName;
  set circleName(String? circleName) => _$this._circleName = circleName;

  String? _lastRecitationAt;
  String? get lastRecitationAt => _$this._lastRecitationAt;
  set lastRecitationAt(String? lastRecitationAt) =>
      _$this._lastRecitationAt = lastRecitationAt;

  NeedsAttentionDtoStudentsWithoutRecitationInnerBuilder() {
    NeedsAttentionDtoStudentsWithoutRecitationInner._defaults(this);
  }

  NeedsAttentionDtoStudentsWithoutRecitationInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _studentId = $v.studentId;
      _name = $v.name;
      _circleName = $v.circleName;
      _lastRecitationAt = $v.lastRecitationAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NeedsAttentionDtoStudentsWithoutRecitationInner other) {
    _$v = other as _$NeedsAttentionDtoStudentsWithoutRecitationInner;
  }

  @override
  void update(
    void Function(NeedsAttentionDtoStudentsWithoutRecitationInnerBuilder)?
    updates,
  ) {
    if (updates != null) updates(this);
  }

  @override
  NeedsAttentionDtoStudentsWithoutRecitationInner build() => _build();

  _$NeedsAttentionDtoStudentsWithoutRecitationInner _build() {
    final _$result =
        _$v ??
        _$NeedsAttentionDtoStudentsWithoutRecitationInner._(
          studentId: BuiltValueNullFieldError.checkNotNull(
            studentId,
            r'NeedsAttentionDtoStudentsWithoutRecitationInner',
            'studentId',
          ),
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'NeedsAttentionDtoStudentsWithoutRecitationInner',
            'name',
          ),
          circleName: BuiltValueNullFieldError.checkNotNull(
            circleName,
            r'NeedsAttentionDtoStudentsWithoutRecitationInner',
            'circleName',
          ),
          lastRecitationAt: lastRecitationAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
