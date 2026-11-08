// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invite_withheld_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$InviteWithheldDto extends InviteWithheldDto {
  @override
  final bool inviteWithheld;

  factory _$InviteWithheldDto([
    void Function(InviteWithheldDtoBuilder)? updates,
  ]) => (InviteWithheldDtoBuilder()..update(updates))._build();

  _$InviteWithheldDto._({required this.inviteWithheld}) : super._();
  @override
  InviteWithheldDto rebuild(void Function(InviteWithheldDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InviteWithheldDtoBuilder toBuilder() =>
      InviteWithheldDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InviteWithheldDto && inviteWithheld == other.inviteWithheld;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, inviteWithheld.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'InviteWithheldDto',
    )..add('inviteWithheld', inviteWithheld)).toString();
  }
}

class InviteWithheldDtoBuilder
    implements Builder<InviteWithheldDto, InviteWithheldDtoBuilder> {
  _$InviteWithheldDto? _$v;

  bool? _inviteWithheld;
  bool? get inviteWithheld => _$this._inviteWithheld;
  set inviteWithheld(bool? inviteWithheld) =>
      _$this._inviteWithheld = inviteWithheld;

  InviteWithheldDtoBuilder() {
    InviteWithheldDto._defaults(this);
  }

  InviteWithheldDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _inviteWithheld = $v.inviteWithheld;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InviteWithheldDto other) {
    _$v = other as _$InviteWithheldDto;
  }

  @override
  void update(void Function(InviteWithheldDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InviteWithheldDto build() => _build();

  _$InviteWithheldDto _build() {
    final _$result =
        _$v ??
        _$InviteWithheldDto._(
          inviteWithheld: BuiltValueNullFieldError.checkNotNull(
            inviteWithheld,
            r'InviteWithheldDto',
            'inviteWithheld',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
