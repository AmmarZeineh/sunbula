// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'needs_attention_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NeedsAttentionDto extends NeedsAttentionDto {
  @override
  final BuiltList<NeedsAttentionDtoStudentsWithoutRecitationInner>
  studentsWithoutRecitation;
  @override
  final BuiltList<NeedsAttentionDtoFrequentAbsencesInner> frequentAbsences;
  @override
  final BuiltList<NeedsAttentionDtoMissedSessionsInner> missedSessions;

  factory _$NeedsAttentionDto([
    void Function(NeedsAttentionDtoBuilder)? updates,
  ]) => (NeedsAttentionDtoBuilder()..update(updates))._build();

  _$NeedsAttentionDto._({
    required this.studentsWithoutRecitation,
    required this.frequentAbsences,
    required this.missedSessions,
  }) : super._();
  @override
  NeedsAttentionDto rebuild(void Function(NeedsAttentionDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NeedsAttentionDtoBuilder toBuilder() =>
      NeedsAttentionDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NeedsAttentionDto &&
        studentsWithoutRecitation == other.studentsWithoutRecitation &&
        frequentAbsences == other.frequentAbsences &&
        missedSessions == other.missedSessions;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, studentsWithoutRecitation.hashCode);
    _$hash = $jc(_$hash, frequentAbsences.hashCode);
    _$hash = $jc(_$hash, missedSessions.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NeedsAttentionDto')
          ..add('studentsWithoutRecitation', studentsWithoutRecitation)
          ..add('frequentAbsences', frequentAbsences)
          ..add('missedSessions', missedSessions))
        .toString();
  }
}

class NeedsAttentionDtoBuilder
    implements Builder<NeedsAttentionDto, NeedsAttentionDtoBuilder> {
  _$NeedsAttentionDto? _$v;

  ListBuilder<NeedsAttentionDtoStudentsWithoutRecitationInner>?
  _studentsWithoutRecitation;
  ListBuilder<NeedsAttentionDtoStudentsWithoutRecitationInner>
  get studentsWithoutRecitation => _$this._studentsWithoutRecitation ??=
      ListBuilder<NeedsAttentionDtoStudentsWithoutRecitationInner>();
  set studentsWithoutRecitation(
    ListBuilder<NeedsAttentionDtoStudentsWithoutRecitationInner>?
    studentsWithoutRecitation,
  ) => _$this._studentsWithoutRecitation = studentsWithoutRecitation;

  ListBuilder<NeedsAttentionDtoFrequentAbsencesInner>? _frequentAbsences;
  ListBuilder<NeedsAttentionDtoFrequentAbsencesInner> get frequentAbsences =>
      _$this._frequentAbsences ??=
          ListBuilder<NeedsAttentionDtoFrequentAbsencesInner>();
  set frequentAbsences(
    ListBuilder<NeedsAttentionDtoFrequentAbsencesInner>? frequentAbsences,
  ) => _$this._frequentAbsences = frequentAbsences;

  ListBuilder<NeedsAttentionDtoMissedSessionsInner>? _missedSessions;
  ListBuilder<NeedsAttentionDtoMissedSessionsInner> get missedSessions =>
      _$this._missedSessions ??=
          ListBuilder<NeedsAttentionDtoMissedSessionsInner>();
  set missedSessions(
    ListBuilder<NeedsAttentionDtoMissedSessionsInner>? missedSessions,
  ) => _$this._missedSessions = missedSessions;

  NeedsAttentionDtoBuilder() {
    NeedsAttentionDto._defaults(this);
  }

  NeedsAttentionDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _studentsWithoutRecitation = $v.studentsWithoutRecitation.toBuilder();
      _frequentAbsences = $v.frequentAbsences.toBuilder();
      _missedSessions = $v.missedSessions.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NeedsAttentionDto other) {
    _$v = other as _$NeedsAttentionDto;
  }

  @override
  void update(void Function(NeedsAttentionDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NeedsAttentionDto build() => _build();

  _$NeedsAttentionDto _build() {
    _$NeedsAttentionDto _$result;
    try {
      _$result =
          _$v ??
          _$NeedsAttentionDto._(
            studentsWithoutRecitation: studentsWithoutRecitation.build(),
            frequentAbsences: frequentAbsences.build(),
            missedSessions: missedSessions.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'studentsWithoutRecitation';
        studentsWithoutRecitation.build();
        _$failedField = 'frequentAbsences';
        frequentAbsences.build();
        _$failedField = 'missedSessions';
        missedSessions.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'NeedsAttentionDto',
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
