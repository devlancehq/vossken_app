// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncStatus {

 bool get on;/// Empty while sync is off.
 String get origin; String get pin;/// Local edits that still have to be sent.
 int get pending;/// Records from the server that didn't open and were set aside.
 int get quarantined;/// The server refused this device's login and nothing synced since.
 bool get loginNeeded;/// Another device signed this one out.
 bool get signedOut;/// Devices the user hasn't acknowledged yet.
 int get newDevices;
/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncStatusCopyWith<SyncStatus> get copyWith => _$SyncStatusCopyWithImpl<SyncStatus>(this as SyncStatus, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SyncStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncStatus&&(identical(other.on, _this.on) || other.on == _this.on)&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.pin, _this.pin) || other.pin == _this.pin)&&(identical(other.pending, _this.pending) || other.pending == _this.pending)&&(identical(other.quarantined, _this.quarantined) || other.quarantined == _this.quarantined)&&(identical(other.loginNeeded, _this.loginNeeded) || other.loginNeeded == _this.loginNeeded)&&(identical(other.signedOut, _this.signedOut) || other.signedOut == _this.signedOut)&&(identical(other.newDevices, _this.newDevices) || other.newDevices == _this.newDevices));
}


@override
int get hashCode {
  final _this = this as SyncStatus;
  return Object.hash(runtimeType,_this.on,_this.origin,_this.pin,_this.pending,_this.quarantined,_this.loginNeeded,_this.signedOut,_this.newDevices);
}

@override
String toString() {
  final _this = this as SyncStatus;
  return 'SyncStatus(on: ${_this.on}, origin: ${_this.origin}, pin: ${_this.pin}, pending: ${_this.pending}, quarantined: ${_this.quarantined}, loginNeeded: ${_this.loginNeeded}, signedOut: ${_this.signedOut}, newDevices: ${_this.newDevices})';
}


}

/// @nodoc
abstract mixin class $SyncStatusCopyWith<$Res>  {
  factory $SyncStatusCopyWith(SyncStatus value, $Res Function(SyncStatus) _then) = _$SyncStatusCopyWithImpl;
@useResult
$Res call({
 bool on, String origin, String pin, int pending, int quarantined, bool loginNeeded, bool signedOut, int newDevices
});




}
/// @nodoc
class _$SyncStatusCopyWithImpl<$Res>
    implements $SyncStatusCopyWith<$Res> {
  _$SyncStatusCopyWithImpl(this._self, this._then);

  final SyncStatus _self;
  final $Res Function(SyncStatus) _then;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? on = null,Object? origin = null,Object? pin = null,Object? pending = null,Object? quarantined = null,Object? loginNeeded = null,Object? signedOut = null,Object? newDevices = null,}) {
  return _then(SyncStatus(
on: null == on ? _self.on : on // ignore: cast_nullable_to_non_nullable
as bool,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String,pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as int,quarantined: null == quarantined ? _self.quarantined : quarantined // ignore: cast_nullable_to_non_nullable
as int,loginNeeded: null == loginNeeded ? _self.loginNeeded : loginNeeded // ignore: cast_nullable_to_non_nullable
as bool,signedOut: null == signedOut ? _self.signedOut : signedOut // ignore: cast_nullable_to_non_nullable
as bool,newDevices: null == newDevices ? _self.newDevices : newDevices // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncStatus].
extension SyncStatusPatterns on SyncStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncStatus value)  $default,){
final _that = this;
switch (_that) {
case _SyncStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncStatus value)?  $default,){
final _that = this;
switch (_that) {
case _SyncStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool on,  String origin,  String pin,  int pending,  int quarantined,  bool loginNeeded,  bool signedOut,  int newDevices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncStatus() when $default != null:
return $default(_that.on,_that.origin,_that.pin,_that.pending,_that.quarantined,_that.loginNeeded,_that.signedOut,_that.newDevices);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool on,  String origin,  String pin,  int pending,  int quarantined,  bool loginNeeded,  bool signedOut,  int newDevices)  $default,) {final _that = this;
switch (_that) {
case _SyncStatus():
return $default(_that.on,_that.origin,_that.pin,_that.pending,_that.quarantined,_that.loginNeeded,_that.signedOut,_that.newDevices);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool on,  String origin,  String pin,  int pending,  int quarantined,  bool loginNeeded,  bool signedOut,  int newDevices)?  $default,) {final _that = this;
switch (_that) {
case _SyncStatus() when $default != null:
return $default(_that.on,_that.origin,_that.pin,_that.pending,_that.quarantined,_that.loginNeeded,_that.signedOut,_that.newDevices);case _:
  return null;

}
}

}

/// @nodoc


class _SyncStatus extends SyncStatus {
  const _SyncStatus({required this.on, this.origin = '', this.pin = '', this.pending = 0, this.quarantined = 0, this.loginNeeded = false, this.signedOut = false, this.newDevices = 0}): super._();
  

@override final  bool on;
/// Empty while sync is off.
@override@JsonKey() final  String origin;
@override@JsonKey() final  String pin;
/// Local edits that still have to be sent.
@override@JsonKey() final  int pending;
/// Records from the server that didn't open and were set aside.
@override@JsonKey() final  int quarantined;
/// The server refused this device's login and nothing synced since.
@override@JsonKey() final  bool loginNeeded;
/// Another device signed this one out.
@override@JsonKey() final  bool signedOut;
/// Devices the user hasn't acknowledged yet.
@override@JsonKey() final  int newDevices;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncStatusCopyWith<_SyncStatus> get copyWith => __$SyncStatusCopyWithImpl<_SyncStatus>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncStatus&&(identical(other.on, on) || other.on == on)&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.pin, pin) || other.pin == pin)&&(identical(other.pending, pending) || other.pending == pending)&&(identical(other.quarantined, quarantined) || other.quarantined == quarantined)&&(identical(other.loginNeeded, loginNeeded) || other.loginNeeded == loginNeeded)&&(identical(other.signedOut, signedOut) || other.signedOut == signedOut)&&(identical(other.newDevices, newDevices) || other.newDevices == newDevices));
}


@override
int get hashCode {
    return Object.hash(runtimeType,on,origin,pin,pending,quarantined,loginNeeded,signedOut,newDevices);
}

@override
String toString() {
    return 'SyncStatus(on: $on, origin: $origin, pin: $pin, pending: $pending, quarantined: $quarantined, loginNeeded: $loginNeeded, signedOut: $signedOut, newDevices: $newDevices)';
}


}

/// @nodoc
abstract mixin class _$SyncStatusCopyWith<$Res> implements $SyncStatusCopyWith<$Res> {
  factory _$SyncStatusCopyWith(_SyncStatus value, $Res Function(_SyncStatus) _then) = __$SyncStatusCopyWithImpl;
@override @useResult
$Res call({
 bool on, String origin, String pin, int pending, int quarantined, bool loginNeeded, bool signedOut, int newDevices
});




}
/// @nodoc
class __$SyncStatusCopyWithImpl<$Res>
    implements _$SyncStatusCopyWith<$Res> {
  __$SyncStatusCopyWithImpl(this._self, this._then);

  final _SyncStatus _self;
  final $Res Function(_SyncStatus) _then;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? on = null,Object? origin = null,Object? pin = null,Object? pending = null,Object? quarantined = null,Object? loginNeeded = null,Object? signedOut = null,Object? newDevices = null,}) {
  return _then(_SyncStatus(
on: null == on ? _self.on : on // ignore: cast_nullable_to_non_nullable
as bool,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String,pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as int,quarantined: null == quarantined ? _self.quarantined : quarantined // ignore: cast_nullable_to_non_nullable
as int,loginNeeded: null == loginNeeded ? _self.loginNeeded : loginNeeded // ignore: cast_nullable_to_non_nullable
as bool,signedOut: null == signedOut ? _self.signedOut : signedOut // ignore: cast_nullable_to_non_nullable
as bool,newDevices: null == newDevices ? _self.newDevices : newDevices // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
