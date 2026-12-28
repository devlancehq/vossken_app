// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_device.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncDevice {

 String get deviceId; String? get name;/// Such as `android`, `ios` or `macos`. Null if unknown.
 String? get platform;/// UTC days. The server keeps no times.
 DateTime get createdDay; DateTime get lastSeenDay;/// Signed out of sync.
 bool get revoked; bool get thisDevice;
/// Create a copy of SyncDevice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncDeviceCopyWith<SyncDevice> get copyWith => _$SyncDeviceCopyWithImpl<SyncDevice>(this as SyncDevice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SyncDevice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncDevice&&(identical(other.deviceId, _this.deviceId) || other.deviceId == _this.deviceId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.createdDay, _this.createdDay) || other.createdDay == _this.createdDay)&&(identical(other.lastSeenDay, _this.lastSeenDay) || other.lastSeenDay == _this.lastSeenDay)&&(identical(other.revoked, _this.revoked) || other.revoked == _this.revoked)&&(identical(other.thisDevice, _this.thisDevice) || other.thisDevice == _this.thisDevice));
}


@override
int get hashCode {
  final _this = this as SyncDevice;
  return Object.hash(runtimeType,_this.deviceId,_this.name,_this.platform,_this.createdDay,_this.lastSeenDay,_this.revoked,_this.thisDevice);
}

@override
String toString() {
  final _this = this as SyncDevice;
  return 'SyncDevice(deviceId: ${_this.deviceId}, name: ${_this.name}, platform: ${_this.platform}, createdDay: ${_this.createdDay}, lastSeenDay: ${_this.lastSeenDay}, revoked: ${_this.revoked}, thisDevice: ${_this.thisDevice})';
}


}

/// @nodoc
abstract mixin class $SyncDeviceCopyWith<$Res>  {
  factory $SyncDeviceCopyWith(SyncDevice value, $Res Function(SyncDevice) _then) = _$SyncDeviceCopyWithImpl;
@useResult
$Res call({
 String deviceId, String? name, String? platform, DateTime createdDay, DateTime lastSeenDay, bool revoked, bool thisDevice
});




}
/// @nodoc
class _$SyncDeviceCopyWithImpl<$Res>
    implements $SyncDeviceCopyWith<$Res> {
  _$SyncDeviceCopyWithImpl(this._self, this._then);

  final SyncDevice _self;
  final $Res Function(SyncDevice) _then;

/// Create a copy of SyncDevice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deviceId = null,Object? name = freezed,Object? platform = freezed,Object? createdDay = null,Object? lastSeenDay = null,Object? revoked = null,Object? thisDevice = null,}) {
  return _then(SyncDevice(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,platform: freezed == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String?,createdDay: null == createdDay ? _self.createdDay : createdDay // ignore: cast_nullable_to_non_nullable
as DateTime,lastSeenDay: null == lastSeenDay ? _self.lastSeenDay : lastSeenDay // ignore: cast_nullable_to_non_nullable
as DateTime,revoked: null == revoked ? _self.revoked : revoked // ignore: cast_nullable_to_non_nullable
as bool,thisDevice: null == thisDevice ? _self.thisDevice : thisDevice // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncDevice].
extension SyncDevicePatterns on SyncDevice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncDevice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncDevice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncDevice value)  $default,){
final _that = this;
switch (_that) {
case _SyncDevice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncDevice value)?  $default,){
final _that = this;
switch (_that) {
case _SyncDevice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String deviceId,  String? name,  String? platform,  DateTime createdDay,  DateTime lastSeenDay,  bool revoked,  bool thisDevice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncDevice() when $default != null:
return $default(_that.deviceId,_that.name,_that.platform,_that.createdDay,_that.lastSeenDay,_that.revoked,_that.thisDevice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String deviceId,  String? name,  String? platform,  DateTime createdDay,  DateTime lastSeenDay,  bool revoked,  bool thisDevice)  $default,) {final _that = this;
switch (_that) {
case _SyncDevice():
return $default(_that.deviceId,_that.name,_that.platform,_that.createdDay,_that.lastSeenDay,_that.revoked,_that.thisDevice);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String deviceId,  String? name,  String? platform,  DateTime createdDay,  DateTime lastSeenDay,  bool revoked,  bool thisDevice)?  $default,) {final _that = this;
switch (_that) {
case _SyncDevice() when $default != null:
return $default(_that.deviceId,_that.name,_that.platform,_that.createdDay,_that.lastSeenDay,_that.revoked,_that.thisDevice);case _:
  return null;

}
}

}

/// @nodoc


class _SyncDevice extends SyncDevice {
  const _SyncDevice({required this.deviceId, this.name, this.platform, required this.createdDay, required this.lastSeenDay, this.revoked = false, this.thisDevice = false}): super._();
  

@override final  String deviceId;
@override final  String? name;
/// Such as `android`, `ios` or `macos`. Null if unknown.
@override final  String? platform;
/// UTC days. The server keeps no times.
@override final  DateTime createdDay;
@override final  DateTime lastSeenDay;
/// Signed out of sync.
@override@JsonKey() final  bool revoked;
@override@JsonKey() final  bool thisDevice;

/// Create a copy of SyncDevice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncDeviceCopyWith<_SyncDevice> get copyWith => __$SyncDeviceCopyWithImpl<_SyncDevice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncDevice&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.name, name) || other.name == name)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.createdDay, createdDay) || other.createdDay == createdDay)&&(identical(other.lastSeenDay, lastSeenDay) || other.lastSeenDay == lastSeenDay)&&(identical(other.revoked, revoked) || other.revoked == revoked)&&(identical(other.thisDevice, thisDevice) || other.thisDevice == thisDevice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,deviceId,name,platform,createdDay,lastSeenDay,revoked,thisDevice);
}

@override
String toString() {
    return 'SyncDevice(deviceId: $deviceId, name: $name, platform: $platform, createdDay: $createdDay, lastSeenDay: $lastSeenDay, revoked: $revoked, thisDevice: $thisDevice)';
}


}

/// @nodoc
abstract mixin class _$SyncDeviceCopyWith<$Res> implements $SyncDeviceCopyWith<$Res> {
  factory _$SyncDeviceCopyWith(_SyncDevice value, $Res Function(_SyncDevice) _then) = __$SyncDeviceCopyWithImpl;
@override @useResult
$Res call({
 String deviceId, String? name, String? platform, DateTime createdDay, DateTime lastSeenDay, bool revoked, bool thisDevice
});




}
/// @nodoc
class __$SyncDeviceCopyWithImpl<$Res>
    implements _$SyncDeviceCopyWith<$Res> {
  __$SyncDeviceCopyWithImpl(this._self, this._then);

  final _SyncDevice _self;
  final $Res Function(_SyncDevice) _then;

/// Create a copy of SyncDevice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deviceId = null,Object? name = freezed,Object? platform = freezed,Object? createdDay = null,Object? lastSeenDay = null,Object? revoked = null,Object? thisDevice = null,}) {
  return _then(_SyncDevice(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,platform: freezed == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String?,createdDay: null == createdDay ? _self.createdDay : createdDay // ignore: cast_nullable_to_non_nullable
as DateTime,lastSeenDay: null == lastSeenDay ? _self.lastSeenDay : lastSeenDay // ignore: cast_nullable_to_non_nullable
as DateTime,revoked: null == revoked ? _self.revoked : revoked // ignore: cast_nullable_to_non_nullable
as bool,thisDevice: null == thisDevice ? _self.thisDevice : thisDevice // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
