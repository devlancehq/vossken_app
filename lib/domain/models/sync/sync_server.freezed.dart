// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_server.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncServer {

/// `https://host[:port]`, without a path.
 String get origin;/// `sha256/<base64>`. Public.
 String get pin; int get api;
/// Create a copy of SyncServer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncServerCopyWith<SyncServer> get copyWith => _$SyncServerCopyWithImpl<SyncServer>(this as SyncServer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SyncServer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncServer&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.pin, _this.pin) || other.pin == _this.pin)&&(identical(other.api, _this.api) || other.api == _this.api));
}


@override
int get hashCode {
  final _this = this as SyncServer;
  return Object.hash(runtimeType,_this.origin,_this.pin,_this.api);
}

@override
String toString() {
  final _this = this as SyncServer;
  return 'SyncServer(origin: ${_this.origin}, pin: ${_this.pin}, api: ${_this.api})';
}


}

/// @nodoc
abstract mixin class $SyncServerCopyWith<$Res>  {
  factory $SyncServerCopyWith(SyncServer value, $Res Function(SyncServer) _then) = _$SyncServerCopyWithImpl;
@useResult
$Res call({
 String origin, String pin, int api
});




}
/// @nodoc
class _$SyncServerCopyWithImpl<$Res>
    implements $SyncServerCopyWith<$Res> {
  _$SyncServerCopyWithImpl(this._self, this._then);

  final SyncServer _self;
  final $Res Function(SyncServer) _then;

/// Create a copy of SyncServer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? origin = null,Object? pin = null,Object? api = null,}) {
  return _then(SyncServer(
origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String,pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,api: null == api ? _self.api : api // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncServer].
extension SyncServerPatterns on SyncServer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncServer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncServer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncServer value)  $default,){
final _that = this;
switch (_that) {
case _SyncServer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncServer value)?  $default,){
final _that = this;
switch (_that) {
case _SyncServer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String origin,  String pin,  int api)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncServer() when $default != null:
return $default(_that.origin,_that.pin,_that.api);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String origin,  String pin,  int api)  $default,) {final _that = this;
switch (_that) {
case _SyncServer():
return $default(_that.origin,_that.pin,_that.api);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String origin,  String pin,  int api)?  $default,) {final _that = this;
switch (_that) {
case _SyncServer() when $default != null:
return $default(_that.origin,_that.pin,_that.api);case _:
  return null;

}
}

}

/// @nodoc


class _SyncServer extends SyncServer {
  const _SyncServer({required this.origin, required this.pin, required this.api}): super._();
  

/// `https://host[:port]`, without a path.
@override final  String origin;
/// `sha256/<base64>`. Public.
@override final  String pin;
@override final  int api;

/// Create a copy of SyncServer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncServerCopyWith<_SyncServer> get copyWith => __$SyncServerCopyWithImpl<_SyncServer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncServer&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.pin, pin) || other.pin == pin)&&(identical(other.api, api) || other.api == api));
}


@override
int get hashCode {
    return Object.hash(runtimeType,origin,pin,api);
}

@override
String toString() {
    return 'SyncServer(origin: $origin, pin: $pin, api: $api)';
}


}

/// @nodoc
abstract mixin class _$SyncServerCopyWith<$Res> implements $SyncServerCopyWith<$Res> {
  factory _$SyncServerCopyWith(_SyncServer value, $Res Function(_SyncServer) _then) = __$SyncServerCopyWithImpl;
@override @useResult
$Res call({
 String origin, String pin, int api
});




}
/// @nodoc
class __$SyncServerCopyWithImpl<$Res>
    implements _$SyncServerCopyWith<$Res> {
  __$SyncServerCopyWithImpl(this._self, this._then);

  final _SyncServer _self;
  final $Res Function(_SyncServer) _then;

/// Create a copy of SyncServer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? origin = null,Object? pin = null,Object? api = null,}) {
  return _then(_SyncServer(
origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String,pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,api: null == api ? _self.api : api // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
