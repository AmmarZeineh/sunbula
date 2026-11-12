// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'replayed_student_response_dto_invites_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReplayedStudentResponseDtoInvitesInner
    extends ReplayedStudentResponseDtoInvitesInner {
  @override
  final String phone;

  factory _$ReplayedStudentResponseDtoInvitesInner([
    void Function(ReplayedStudentResponseDtoInvitesInnerBuilder)? updates,
  ]) => (ReplayedStudentResponseDtoInvitesInnerBuilder()..update(updates))
      ._build();

  _$ReplayedStudentResponseDtoInvitesInner._({required this.phone}) : super._();
  @override
  ReplayedStudentResponseDtoInvitesInner rebuild(
    void Function(ReplayedStudentResponseDtoInvitesInnerBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  ReplayedStudentResponseDtoInvitesInnerBuilder toBuilder() =>
      ReplayedStudentResponseDtoInvitesInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReplayedStudentResponseDtoInvitesInner &&
        phone == other.phone;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'ReplayedStudentResponseDtoInvitesInner',
    )..add('phone', phone)).toString();
  }
}

class ReplayedStudentResponseDtoInvitesInnerBuilder
    implements
        Builder<
          ReplayedStudentResponseDtoInvitesInner,
          ReplayedStudentResponseDtoInvitesInnerBuilder
        > {
  _$ReplayedStudentResponseDtoInvitesInner? _$v;

  String? _phone;
  String? get phone => _$this._phone;
  set phone(String? phone) => _$this._phone = phone;

  ReplayedStudentResponseDtoInvitesInnerBuilder() {
    ReplayedStudentResponseDtoInvitesInner._defaults(this);
  }

  ReplayedStudentResponseDtoInvitesInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _phone = $v.phone;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReplayedStudentResponseDtoInvitesInner other) {
    _$v = other as _$ReplayedStudentResponseDtoInvitesInner;
  }

  @override
  void update(
    void Function(ReplayedStudentResponseDtoInvitesInnerBuilder)? updates,
  ) {
    if (updates != null) updates(this);
  }

  @override
  ReplayedStudentResponseDtoInvitesInner build() => _build();

  _$ReplayedStudentResponseDtoInvitesInner _build() {
    final _$result =
        _$v ??
        _$ReplayedStudentResponseDtoInvitesInner._(
          phone: BuiltValueNullFieldError.checkNotNull(
            phone,
            r'ReplayedStudentResponseDtoInvitesInner',
            'phone',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
