// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'version_origin.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VersionOrigin {

/// Null if the device is unknown.
 String? get deviceName; bool get thisDevice; DateTime get at;
/// Create a copy of VersionOrigin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VersionOriginCopyWith<VersionOrigin> get copyWith => _$VersionOriginCopyWithImpl<VersionOrigin>(this as VersionOrigin, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VersionOrigin;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VersionOrigin&&(identical(other.deviceName, _this.deviceName) || other.deviceName == _this.deviceName)&&(identical(other.thisDevice, _this.thisDevice) || other.thisDevice == _this.thisDevice)&&(identical(other.at, _this.at) || other.at == _this.at));
}


@override
int get hashCode {
  final _this = this as VersionOrigin;
  return Object.hash(runtimeType,_this.deviceName,_this.thisDevice,_this.at);
}

@override
String toString() {
  final _this = this as VersionOrigin;
  return 'VersionOrigin(deviceName: ${_this.deviceName}, thisDevice: ${_this.thisDevice}, at: ${_this.at})';
}


}

/// @nodoc
abstract mixin class $VersionOriginCopyWith<$Res>  {
  factory $VersionOriginCopyWith(VersionOrigin value, $Res Function(VersionOrigin) _then) = _$VersionOriginCopyWithImpl;
@useResult
$Res call({
 String? deviceName, bool thisDevice, DateTime at
});




}
/// @nodoc
class _$VersionOriginCopyWithImpl<$Res>
    implements $VersionOriginCopyWith<$Res> {
  _$VersionOriginCopyWithImpl(this._self, this._then);

  final VersionOrigin _self;
  final $Res Function(VersionOrigin) _then;

/// Create a copy of VersionOrigin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deviceName = freezed,Object? thisDevice = null,Object? at = null,}) {
  return _then(VersionOrigin(
deviceName: freezed == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as String?,thisDevice: null == thisDevice ? _self.thisDevice : thisDevice // ignore: cast_nullable_to_non_nullable
as bool,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [VersionOrigin].
extension VersionOriginPatterns on VersionOrigin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VersionOrigin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VersionOrigin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VersionOrigin value)  $default,){
final _that = this;
switch (_that) {
case _VersionOrigin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VersionOrigin value)?  $default,){
final _that = this;
switch (_that) {
case _VersionOrigin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? deviceName,  bool thisDevice,  DateTime at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VersionOrigin() when $default != null:
return $default(_that.deviceName,_that.thisDevice,_that.at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? deviceName,  bool thisDevice,  DateTime at)  $default,) {final _that = this;
switch (_that) {
case _VersionOrigin():
return $default(_that.deviceName,_that.thisDevice,_that.at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? deviceName,  bool thisDevice,  DateTime at)?  $default,) {final _that = this;
switch (_that) {
case _VersionOrigin() when $default != null:
return $default(_that.deviceName,_that.thisDevice,_that.at);case _:
  return null;

}
}

}

/// @nodoc


class _VersionOrigin implements VersionOrigin {
  const _VersionOrigin({this.deviceName, required this.thisDevice, required this.at});
  

/// Null if the device is unknown.
@override final  String? deviceName;
@override final  bool thisDevice;
@override final  DateTime at;

/// Create a copy of VersionOrigin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VersionOriginCopyWith<_VersionOrigin> get copyWith => __$VersionOriginCopyWithImpl<_VersionOrigin>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VersionOrigin&&(identical(other.deviceName, deviceName) || other.deviceName == deviceName)&&(identical(other.thisDevice, thisDevice) || other.thisDevice == thisDevice)&&(identical(other.at, at) || other.at == at));
}


@override
int get hashCode {
    return Object.hash(runtimeType,deviceName,thisDevice,at);
}

@override
String toString() {
    return 'VersionOrigin(deviceName: $deviceName, thisDevice: $thisDevice, at: $at)';
}


}

/// @nodoc
abstract mixin class _$VersionOriginCopyWith<$Res> implements $VersionOriginCopyWith<$Res> {
  factory _$VersionOriginCopyWith(_VersionOrigin value, $Res Function(_VersionOrigin) _then) = __$VersionOriginCopyWithImpl;
@override @useResult
$Res call({
 String? deviceName, bool thisDevice, DateTime at
});




}
/// @nodoc
class __$VersionOriginCopyWithImpl<$Res>
    implements _$VersionOriginCopyWith<$Res> {
  __$VersionOriginCopyWithImpl(this._self, this._then);

  final _VersionOrigin _self;
  final $Res Function(_VersionOrigin) _then;

/// Create a copy of VersionOrigin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deviceName = freezed,Object? thisDevice = null,Object? at = null,}) {
  return _then(_VersionOrigin(
deviceName: freezed == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as String?,thisDevice: null == thisDevice ? _self.thisDevice : thisDevice // ignore: cast_nullable_to_non_nullable
as bool,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
