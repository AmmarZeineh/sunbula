// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'circles_controller_invite_teacher201_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CirclesControllerInviteTeacher201Response
    extends CirclesControllerInviteTeacher201Response {
  @override
  final OneOf oneOf;

  factory _$CirclesControllerInviteTeacher201Response([
    void Function(CirclesControllerInviteTeacher201ResponseBuilder)? updates,
  ]) => (CirclesControllerInviteTeacher201ResponseBuilder()..update(updates))
      ._build();

  _$CirclesControllerInviteTeacher201Response._({required this.oneOf})
    : super._();
  @override
  CirclesControllerInviteTeacher201Response rebuild(
    void Function(CirclesControllerInviteTeacher201ResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  CirclesControllerInviteTeacher201ResponseBuilder toBuilder() =>
      CirclesControllerInviteTeacher201ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CirclesControllerInviteTeacher201Response &&
        oneOf == other.oneOf;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, oneOf.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'CirclesControllerInviteTeacher201Response',
    )..add('oneOf', oneOf)).toString();
  }
}

class CirclesControllerInviteTeacher201ResponseBuilder
    implements
        Builder<
          CirclesControllerInviteTeacher201Response,
          CirclesControllerInviteTeacher201ResponseBuilder
        > {
  _$CirclesControllerInviteTeacher201Response? _$v;

  OneOf? _oneOf;
  OneOf? get oneOf => _$this._oneOf;
  set oneOf(OneOf? oneOf) => _$this._oneOf = oneOf;

  CirclesControllerInviteTeacher201ResponseBuilder() {
    CirclesControllerInviteTeacher201Response._defaults(this);
  }

  CirclesControllerInviteTeacher201ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _oneOf = $v.oneOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CirclesControllerInviteTeacher201Response other) {
    _$v = other as _$CirclesControllerInviteTeacher201Response;
  }

  @override
  void update(
    void Function(CirclesControllerInviteTeacher201ResponseBuilder)? updates,
  ) {
    if (updates != null) updates(this);
  }

  @override
  CirclesControllerInviteTeacher201Response build() => _build();

  _$CirclesControllerInviteTeacher201Response _build() {
    final _$result =
        _$v ??
        _$CirclesControllerInviteTeacher201Response._(
          oneOf: BuiltValueNullFieldError.checkNotNull(
            oneOf,
            r'CirclesControllerInviteTeacher201Response',
            'oneOf',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
