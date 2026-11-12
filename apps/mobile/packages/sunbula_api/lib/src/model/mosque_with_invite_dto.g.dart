// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mosque_with_invite_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MosqueWithInviteDto extends MosqueWithInviteDto {
  @override
  final MosqueDto mosque;
  @override
  final IssuedInviteDto? invite;

  factory _$MosqueWithInviteDto([
    void Function(MosqueWithInviteDtoBuilder)? updates,
  ]) => (MosqueWithInviteDtoBuilder()..update(updates))._build();

  _$MosqueWithInviteDto._({required this.mosque, this.invite}) : super._();
  @override
  MosqueWithInviteDto rebuild(
    void Function(MosqueWithInviteDtoBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  MosqueWithInviteDtoBuilder toBuilder() =>
      MosqueWithInviteDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MosqueWithInviteDto &&
        mosque == other.mosque &&
        invite == other.invite;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, mosque.hashCode);
    _$hash = $jc(_$hash, invite.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MosqueWithInviteDto')
          ..add('mosque', mosque)
          ..add('invite', invite))
        .toString();
  }
}

class MosqueWithInviteDtoBuilder
    implements Builder<MosqueWithInviteDto, MosqueWithInviteDtoBuilder> {
  _$MosqueWithInviteDto? _$v;

  MosqueDtoBuilder? _mosque;
  MosqueDtoBuilder get mosque => _$this._mosque ??= MosqueDtoBuilder();
  set mosque(MosqueDtoBuilder? mosque) => _$this._mosque = mosque;

  IssuedInviteDtoBuilder? _invite;
  IssuedInviteDtoBuilder get invite =>
      _$this._invite ??= IssuedInviteDtoBuilder();
  set invite(IssuedInviteDtoBuilder? invite) => _$this._invite = invite;

  MosqueWithInviteDtoBuilder() {
    MosqueWithInviteDto._defaults(this);
  }

  MosqueWithInviteDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _mosque = $v.mosque.toBuilder();
      _invite = $v.invite?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MosqueWithInviteDto other) {
    _$v = other as _$MosqueWithInviteDto;
  }

  @override
  void update(void Function(MosqueWithInviteDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MosqueWithInviteDto build() => _build();

  _$MosqueWithInviteDto _build() {
    _$MosqueWithInviteDto _$result;
    try {
      _$result =
          _$v ??
          _$MosqueWithInviteDto._(
            mosque: mosque.build(),
            invite: _invite?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'mosque';
        mosque.build();
        _$failedField = 'invite';
        _invite?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'MosqueWithInviteDto',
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
