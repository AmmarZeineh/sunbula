// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'outbox_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OutboxItem {

 String get id; String get accountId; OutboxKind get kind; Map<String, Object?> get payload;/// When it was queued (UTC): the order items are sent in.
 DateTime get createdAt; int get attempts;/// Not to be sent before then (UTC); null when it may go now.
 DateTime? get nextAttemptAt; String? get lastErrorCode; OutboxState get state;
/// Create a copy of OutboxItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutboxItemCopyWith<OutboxItem> get copyWith => _$OutboxItemCopyWithImpl<OutboxItem>(this as OutboxItem, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutboxItem&&(identical(other.id, id) || other.id == id)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.kind, kind) || other.kind == kind)&&const DeepCollectionEquality().equals(other.payload, payload)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.attempts, attempts) || other.attempts == attempts)&&(identical(other.nextAttemptAt, nextAttemptAt) || other.nextAttemptAt == nextAttemptAt)&&(identical(other.lastErrorCode, lastErrorCode) || other.lastErrorCode == lastErrorCode)&&(identical(other.state, state) || other.state == state));
}


@override
int get hashCode => Object.hash(runtimeType,id,accountId,kind,const DeepCollectionEquality().hash(payload),createdAt,attempts,nextAttemptAt,lastErrorCode,state);

@override
String toString() {
  return 'OutboxItem(id: $id, accountId: $accountId, kind: $kind, payload: $payload, createdAt: $createdAt, attempts: $attempts, nextAttemptAt: $nextAttemptAt, lastErrorCode: $lastErrorCode, state: $state)';
}


}

/// @nodoc
abstract mixin class $OutboxItemCopyWith<$Res>  {
  factory $OutboxItemCopyWith(OutboxItem value, $Res Function(OutboxItem) _then) = _$OutboxItemCopyWithImpl;
@useResult
$Res call({
 String id, String accountId, OutboxKind kind, Map<String, Object?> payload, DateTime createdAt, int attempts, DateTime? nextAttemptAt, String? lastErrorCode, OutboxState state
});




}
/// @nodoc
class _$OutboxItemCopyWithImpl<$Res>
    implements $OutboxItemCopyWith<$Res> {
  _$OutboxItemCopyWithImpl(this._self, this._then);

  final OutboxItem _self;
  final $Res Function(OutboxItem) _then;

/// Create a copy of OutboxItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? accountId = null,Object? kind = null,Object? payload = null,Object? createdAt = null,Object? attempts = null,Object? nextAttemptAt = freezed,Object? lastErrorCode = freezed,Object? state = null,}) {
  return _then(OutboxItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as OutboxKind,payload: null == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,attempts: null == attempts ? _self.attempts : attempts // ignore: cast_nullable_to_non_nullable
as int,nextAttemptAt: freezed == nextAttemptAt ? _self.nextAttemptAt : nextAttemptAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastErrorCode: freezed == lastErrorCode ? _self.lastErrorCode : lastErrorCode // ignore: cast_nullable_to_non_nullable
as String?,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as OutboxState,
  ));
}

}


/// Adds pattern-matching-related methods to [OutboxItem].
extension OutboxItemPatterns on OutboxItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutboxItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutboxItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutboxItem value)  $default,){
final _that = this;
switch (_that) {
case _OutboxItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutboxItem value)?  $default,){
final _that = this;
switch (_that) {
case _OutboxItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String accountId,  OutboxKind kind,  Map<String, Object?> payload,  DateTime createdAt,  int attempts,  DateTime? nextAttemptAt,  String? lastErrorCode,  OutboxState state)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutboxItem() when $default != null:
return $default(_that.id,_that.accountId,_that.kind,_that.payload,_that.createdAt,_that.attempts,_that.nextAttemptAt,_that.lastErrorCode,_that.state);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String accountId,  OutboxKind kind,  Map<String, Object?> payload,  DateTime createdAt,  int attempts,  DateTime? nextAttemptAt,  String? lastErrorCode,  OutboxState state)  $default,) {final _that = this;
switch (_that) {
case _OutboxItem():
return $default(_that.id,_that.accountId,_that.kind,_that.payload,_that.createdAt,_that.attempts,_that.nextAttemptAt,_that.lastErrorCode,_that.state);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String accountId,  OutboxKind kind,  Map<String, Object?> payload,  DateTime createdAt,  int attempts,  DateTime? nextAttemptAt,  String? lastErrorCode,  OutboxState state)?  $default,) {final _that = this;
switch (_that) {
case _OutboxItem() when $default != null:
return $default(_that.id,_that.accountId,_that.kind,_that.payload,_that.createdAt,_that.attempts,_that.nextAttemptAt,_that.lastErrorCode,_that.state);case _:
  return null;

}
}

}

/// @nodoc


class _OutboxItem extends OutboxItem {
  const _OutboxItem({required this.id, required this.accountId, required this.kind, required  Map<String, Object?> payload, required this.createdAt, required this.attempts, this.nextAttemptAt, this.lastErrorCode, required this.state}): _payload = payload,super._();
  

@override final  String id;
@override final  String accountId;
@override final  OutboxKind kind;
 final  Map<String, Object?> _payload;
@override Map<String, Object?> get payload {
  if (_payload is EqualUnmodifiableMapView) return _payload;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_payload);
}

/// When it was queued (UTC): the order items are sent in.
@override final  DateTime createdAt;
@override final  int attempts;
/// Not to be sent before then (UTC); null when it may go now.
@override final  DateTime? nextAttemptAt;
@override final  String? lastErrorCode;
@override final  OutboxState state;

/// Create a copy of OutboxItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutboxItemCopyWith<_OutboxItem> get copyWith => __$OutboxItemCopyWithImpl<_OutboxItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutboxItem&&(identical(other.id, id) || other.id == id)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.kind, kind) || other.kind == kind)&&const DeepCollectionEquality().equals(other._payload, _payload)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.attempts, attempts) || other.attempts == attempts)&&(identical(other.nextAttemptAt, nextAttemptAt) || other.nextAttemptAt == nextAttemptAt)&&(identical(other.lastErrorCode, lastErrorCode) || other.lastErrorCode == lastErrorCode)&&(identical(other.state, state) || other.state == state));
}


@override
int get hashCode => Object.hash(runtimeType,id,accountId,kind,const DeepCollectionEquality().hash(_payload),createdAt,attempts,nextAttemptAt,lastErrorCode,state);

@override
String toString() {
  return 'OutboxItem(id: $id, accountId: $accountId, kind: $kind, payload: $payload, createdAt: $createdAt, attempts: $attempts, nextAttemptAt: $nextAttemptAt, lastErrorCode: $lastErrorCode, state: $state)';
}


}

/// @nodoc
abstract mixin class _$OutboxItemCopyWith<$Res> implements $OutboxItemCopyWith<$Res> {
  factory _$OutboxItemCopyWith(_OutboxItem value, $Res Function(_OutboxItem) _then) = __$OutboxItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String accountId, OutboxKind kind, Map<String, Object?> payload, DateTime createdAt, int attempts, DateTime? nextAttemptAt, String? lastErrorCode, OutboxState state
});




}
/// @nodoc
class __$OutboxItemCopyWithImpl<$Res>
    implements _$OutboxItemCopyWith<$Res> {
  __$OutboxItemCopyWithImpl(this._self, this._then);

  final _OutboxItem _self;
  final $Res Function(_OutboxItem) _then;

/// Create a copy of OutboxItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? accountId = null,Object? kind = null,Object? payload = null,Object? createdAt = null,Object? attempts = null,Object? nextAttemptAt = freezed,Object? lastErrorCode = freezed,Object? state = null,}) {
  return _then(_OutboxItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as OutboxKind,payload: null == payload ? _self._payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,attempts: null == attempts ? _self.attempts : attempts // ignore: cast_nullable_to_non_nullable
as int,nextAttemptAt: freezed == nextAttemptAt ? _self.nextAttemptAt : nextAttemptAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastErrorCode: freezed == lastErrorCode ? _self.lastErrorCode : lastErrorCode // ignore: cast_nullable_to_non_nullable
as String?,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as OutboxState,
  ));
}


}

// dart format on
