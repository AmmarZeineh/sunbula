// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_guardian_response_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AddGuardianResponseDto extends AddGuardianResponseDto {
  @override
  final IssuedInviteDto? invite;
  @override
  final bool? inviteWithheld;

  factory _$AddGuardianResponseDto([
    void Function(AddGuardianResponseDtoBuilder)? updates,
  ]) => (AddGuardianResponseDtoBuilder()..update(updates))._build();

  _$AddGuardianResponseDto._({this.invite, this.inviteWithheld}) : super._();
  @override
  AddGuardianResponseDto rebuild(
    void Function(AddGuardianResponseDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  AddGuardianResponseDtoBuilder toBuilder() =>
      AddGuardianResponseDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AddGuardianResponseDto &&
        invite == other.invite &&
        inviteWithheld == other.inviteWithheld;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, invite.hashCode);
    _$hash = $jc(_$hash, inviteWithheld.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AddGuardianResponseDto')
          ..add('invite', invite)
          ..add('inviteWithheld', inviteWithheld))
        .toString();
  }
}

class AddGuardianResponseDtoBuilder
    implements Builder<AddGuardianResponseDto, AddGuardianResponseDtoBuilder> {
  _$AddGuardianResponseDto? _$v;

  IssuedInviteDtoBuilder? _invite;
  IssuedInviteDtoBuilder get invite =>
      _$this._invite ??= IssuedInviteDtoBuilder();
  set invite(IssuedInviteDtoBuilder? invite) => _$this._invite = invite;

  bool? _inviteWithheld;
  bool? get inviteWithheld => _$this._inviteWithheld;
  set inviteWithheld(bool? inviteWithheld) =>
      _$this._inviteWithheld = inviteWithheld;

  AddGuardianResponseDtoBuilder() {
    AddGuardianResponseDto._defaults(this);
  }

  AddGuardianResponseDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _invite = $v.invite?.toBuilder();
      _inviteWithheld = $v.inviteWithheld;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AddGuardianResponseDto other) {
    _$v = other as _$AddGuardianResponseDto;
  }

  @override
  void update(void Function(AddGuardianResponseDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AddGuardianResponseDto build() => _build();

  _$AddGuardianResponseDto _build() {
    _$AddGuardianResponseDto _$result;
    try {
      _$result =
          _$v ??
          _$AddGuardianResponseDto._(
            invite: _invite?.build(),
            inviteWithheld: inviteWithheld,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'invite';
        _invite?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'AddGuardianResponseDto',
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
