// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'circle_with_invite_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CircleWithInviteDto extends CircleWithInviteDto {
  @override
  final CircleDto circle;
  @override
  final IssuedInviteDto? invite;
  @override
  final bool? inviteWithheld;

  factory _$CircleWithInviteDto([
    void Function(CircleWithInviteDtoBuilder)? updates,
  ]) => (CircleWithInviteDtoBuilder()..update(updates))._build();

  _$CircleWithInviteDto._({
    required this.circle,
    this.invite,
    this.inviteWithheld,
  }) : super._();
  @override
  CircleWithInviteDto rebuild(
    void Function(CircleWithInviteDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  CircleWithInviteDtoBuilder toBuilder() =>
      CircleWithInviteDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CircleWithInviteDto &&
        circle == other.circle &&
        invite == other.invite &&
        inviteWithheld == other.inviteWithheld;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, circle.hashCode);
    _$hash = $jc(_$hash, invite.hashCode);
    _$hash = $jc(_$hash, inviteWithheld.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CircleWithInviteDto')
          ..add('circle', circle)
          ..add('invite', invite)
          ..add('inviteWithheld', inviteWithheld))
        .toString();
  }
}

class CircleWithInviteDtoBuilder
    implements Builder<CircleWithInviteDto, CircleWithInviteDtoBuilder> {
  _$CircleWithInviteDto? _$v;

  CircleDtoBuilder? _circle;
  CircleDtoBuilder get circle => _$this._circle ??= CircleDtoBuilder();
  set circle(CircleDtoBuilder? circle) => _$this._circle = circle;

  IssuedInviteDtoBuilder? _invite;
  IssuedInviteDtoBuilder get invite =>
      _$this._invite ??= IssuedInviteDtoBuilder();
  set invite(IssuedInviteDtoBuilder? invite) => _$this._invite = invite;

  bool? _inviteWithheld;
  bool? get inviteWithheld => _$this._inviteWithheld;
  set inviteWithheld(bool? inviteWithheld) =>
      _$this._inviteWithheld = inviteWithheld;

  CircleWithInviteDtoBuilder() {
    CircleWithInviteDto._defaults(this);
  }

  CircleWithInviteDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _circle = $v.circle.toBuilder();
      _invite = $v.invite?.toBuilder();
      _inviteWithheld = $v.inviteWithheld;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CircleWithInviteDto other) {
    _$v = other as _$CircleWithInviteDto;
  }

  @override
  void update(void Function(CircleWithInviteDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CircleWithInviteDto build() => _build();

  _$CircleWithInviteDto _build() {
    _$CircleWithInviteDto _$result;
    try {
      _$result =
          _$v ??
          _$CircleWithInviteDto._(
            circle: circle.build(),
            invite: _invite?.build(),
            inviteWithheld: inviteWithheld,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'circle';
        circle.build();
        _$failedField = 'invite';
        _invite?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'CircleWithInviteDto',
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
