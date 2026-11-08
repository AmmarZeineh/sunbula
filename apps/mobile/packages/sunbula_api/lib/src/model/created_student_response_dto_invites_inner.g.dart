// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'created_student_response_dto_invites_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CreatedStudentResponseDtoInvitesInner
    extends CreatedStudentResponseDtoInvitesInner {
  @override
  final String phone;
  @override
  final IssuedInviteDto? invite;
  @override
  final bool? inviteWithheld;

  factory _$CreatedStudentResponseDtoInvitesInner([
    void Function(CreatedStudentResponseDtoInvitesInnerBuilder)? updates,
  ]) => (CreatedStudentResponseDtoInvitesInnerBuilder()..update(updates))
      ._build();

  _$CreatedStudentResponseDtoInvitesInner._({
    required this.phone,
    this.invite,
    this.inviteWithheld,
  }) : super._();
  @override
  CreatedStudentResponseDtoInvitesInner rebuild(
    void Function(CreatedStudentResponseDtoInvitesInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  CreatedStudentResponseDtoInvitesInnerBuilder toBuilder() =>
      CreatedStudentResponseDtoInvitesInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CreatedStudentResponseDtoInvitesInner &&
        phone == other.phone &&
        invite == other.invite &&
        inviteWithheld == other.inviteWithheld;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, invite.hashCode);
    _$hash = $jc(_$hash, inviteWithheld.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
            r'CreatedStudentResponseDtoInvitesInner',
          )
          ..add('phone', phone)
          ..add('invite', invite)
          ..add('inviteWithheld', inviteWithheld))
        .toString();
  }
}

class CreatedStudentResponseDtoInvitesInnerBuilder
    implements
        Builder<
          CreatedStudentResponseDtoInvitesInner,
          CreatedStudentResponseDtoInvitesInnerBuilder
        > {
  _$CreatedStudentResponseDtoInvitesInner? _$v;

  String? _phone;
  String? get phone => _$this._phone;
  set phone(String? phone) => _$this._phone = phone;

  IssuedInviteDtoBuilder? _invite;
  IssuedInviteDtoBuilder get invite =>
      _$this._invite ??= IssuedInviteDtoBuilder();
  set invite(IssuedInviteDtoBuilder? invite) => _$this._invite = invite;

  bool? _inviteWithheld;
  bool? get inviteWithheld => _$this._inviteWithheld;
  set inviteWithheld(bool? inviteWithheld) =>
      _$this._inviteWithheld = inviteWithheld;

  CreatedStudentResponseDtoInvitesInnerBuilder() {
    CreatedStudentResponseDtoInvitesInner._defaults(this);
  }

  CreatedStudentResponseDtoInvitesInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _phone = $v.phone;
      _invite = $v.invite?.toBuilder();
      _inviteWithheld = $v.inviteWithheld;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CreatedStudentResponseDtoInvitesInner other) {
    _$v = other as _$CreatedStudentResponseDtoInvitesInner;
  }

  @override
  void update(
    void Function(CreatedStudentResponseDtoInvitesInnerBuilder)? updates,
  ) {
    if (updates != null) updates(this);
  }

  @override
  CreatedStudentResponseDtoInvitesInner build() => _build();

  _$CreatedStudentResponseDtoInvitesInner _build() {
    _$CreatedStudentResponseDtoInvitesInner _$result;
    try {
      _$result =
          _$v ??
          _$CreatedStudentResponseDtoInvitesInner._(
            phone: BuiltValueNullFieldError.checkNotNull(
              phone,
              r'CreatedStudentResponseDtoInvitesInner',
              'phone',
            ),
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
          r'CreatedStudentResponseDtoInvitesInner',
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
