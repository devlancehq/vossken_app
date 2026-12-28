// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'provider_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProviderStatus {

 bool get supported; bool get passwordsEnabled; bool get passkeysEnabled;/// Older Android versions support passwords only.
 bool get passkeysSupported;/// The system's version if it is too old for passwords or passkeys.
 String? get outdatedSystem;
/// Create a copy of ProviderStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProviderStatusCopyWith<ProviderStatus> get copyWith => _$ProviderStatusCopyWithImpl<ProviderStatus>(this as ProviderStatus, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProviderStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProviderStatus&&(identical(other.supported, _this.supported) || other.supported == _this.supported)&&(identical(other.passwordsEnabled, _this.passwordsEnabled) || other.passwordsEnabled == _this.passwordsEnabled)&&(identical(other.passkeysEnabled, _this.passkeysEnabled) || other.passkeysEnabled == _this.passkeysEnabled)&&(identical(other.passkeysSupported, _this.passkeysSupported) || other.passkeysSupported == _this.passkeysSupported)&&(identical(other.outdatedSystem, _this.outdatedSystem) || other.outdatedSystem == _this.outdatedSystem));
}


@override
int get hashCode {
  final _this = this as ProviderStatus;
  return Object.hash(runtimeType,_this.supported,_this.passwordsEnabled,_this.passkeysEnabled,_this.passkeysSupported,_this.outdatedSystem);
}

@override
String toString() {
  final _this = this as ProviderStatus;
  return 'ProviderStatus(supported: ${_this.supported}, passwordsEnabled: ${_this.passwordsEnabled}, passkeysEnabled: ${_this.passkeysEnabled}, passkeysSupported: ${_this.passkeysSupported}, outdatedSystem: ${_this.outdatedSystem})';
}


}

/// @nodoc
abstract mixin class $ProviderStatusCopyWith<$Res>  {
  factory $ProviderStatusCopyWith(ProviderStatus value, $Res Function(ProviderStatus) _then) = _$ProviderStatusCopyWithImpl;
@useResult
$Res call({
 bool supported, bool passwordsEnabled, bool passkeysEnabled, bool passkeysSupported, String? outdatedSystem
});




}
/// @nodoc
class _$ProviderStatusCopyWithImpl<$Res>
    implements $ProviderStatusCopyWith<$Res> {
  _$ProviderStatusCopyWithImpl(this._self, this._then);

  final ProviderStatus _self;
  final $Res Function(ProviderStatus) _then;

/// Create a copy of ProviderStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? supported = null,Object? passwordsEnabled = null,Object? passkeysEnabled = null,Object? passkeysSupported = null,Object? outdatedSystem = freezed,}) {
  return _then(ProviderStatus(
supported: null == supported ? _self.supported : supported // ignore: cast_nullable_to_non_nullable
as bool,passwordsEnabled: null == passwordsEnabled ? _self.passwordsEnabled : passwordsEnabled // ignore: cast_nullable_to_non_nullable
as bool,passkeysEnabled: null == passkeysEnabled ? _self.passkeysEnabled : passkeysEnabled // ignore: cast_nullable_to_non_nullable
as bool,passkeysSupported: null == passkeysSupported ? _self.passkeysSupported : passkeysSupported // ignore: cast_nullable_to_non_nullable
as bool,outdatedSystem: freezed == outdatedSystem ? _self.outdatedSystem : outdatedSystem // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProviderStatus].
extension ProviderStatusPatterns on ProviderStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProviderStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProviderStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProviderStatus value)  $default,){
final _that = this;
switch (_that) {
case _ProviderStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProviderStatus value)?  $default,){
final _that = this;
switch (_that) {
case _ProviderStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool supported,  bool passwordsEnabled,  bool passkeysEnabled,  bool passkeysSupported,  String? outdatedSystem)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProviderStatus() when $default != null:
return $default(_that.supported,_that.passwordsEnabled,_that.passkeysEnabled,_that.passkeysSupported,_that.outdatedSystem);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool supported,  bool passwordsEnabled,  bool passkeysEnabled,  bool passkeysSupported,  String? outdatedSystem)  $default,) {final _that = this;
switch (_that) {
case _ProviderStatus():
return $default(_that.supported,_that.passwordsEnabled,_that.passkeysEnabled,_that.passkeysSupported,_that.outdatedSystem);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool supported,  bool passwordsEnabled,  bool passkeysEnabled,  bool passkeysSupported,  String? outdatedSystem)?  $default,) {final _that = this;
switch (_that) {
case _ProviderStatus() when $default != null:
return $default(_that.supported,_that.passwordsEnabled,_that.passkeysEnabled,_that.passkeysSupported,_that.outdatedSystem);case _:
  return null;

}
}

}

/// @nodoc


class _ProviderStatus extends ProviderStatus {
  const _ProviderStatus({this.supported = false, this.passwordsEnabled = false, this.passkeysEnabled = false, this.passkeysSupported = false, this.outdatedSystem}): super._();
  

@override@JsonKey() final  bool supported;
@override@JsonKey() final  bool passwordsEnabled;
@override@JsonKey() final  bool passkeysEnabled;
/// Older Android versions support passwords only.
@override@JsonKey() final  bool passkeysSupported;
/// The system's version if it is too old for passwords or passkeys.
@override final  String? outdatedSystem;

/// Create a copy of ProviderStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProviderStatusCopyWith<_ProviderStatus> get copyWith => __$ProviderStatusCopyWithImpl<_ProviderStatus>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProviderStatus&&(identical(other.supported, supported) || other.supported == supported)&&(identical(other.passwordsEnabled, passwordsEnabled) || other.passwordsEnabled == passwordsEnabled)&&(identical(other.passkeysEnabled, passkeysEnabled) || other.passkeysEnabled == passkeysEnabled)&&(identical(other.passkeysSupported, passkeysSupported) || other.passkeysSupported == passkeysSupported)&&(identical(other.outdatedSystem, outdatedSystem) || other.outdatedSystem == outdatedSystem));
}


@override
int get hashCode {
    return Object.hash(runtimeType,supported,passwordsEnabled,passkeysEnabled,passkeysSupported,outdatedSystem);
}

@override
String toString() {
    return 'ProviderStatus(supported: $supported, passwordsEnabled: $passwordsEnabled, passkeysEnabled: $passkeysEnabled, passkeysSupported: $passkeysSupported, outdatedSystem: $outdatedSystem)';
}


}

/// @nodoc
abstract mixin class _$ProviderStatusCopyWith<$Res> implements $ProviderStatusCopyWith<$Res> {
  factory _$ProviderStatusCopyWith(_ProviderStatus value, $Res Function(_ProviderStatus) _then) = __$ProviderStatusCopyWithImpl;
@override @useResult
$Res call({
 bool supported, bool passwordsEnabled, bool passkeysEnabled, bool passkeysSupported, String? outdatedSystem
});




}
/// @nodoc
class __$ProviderStatusCopyWithImpl<$Res>
    implements _$ProviderStatusCopyWith<$Res> {
  __$ProviderStatusCopyWithImpl(this._self, this._then);

  final _ProviderStatus _self;
  final $Res Function(_ProviderStatus) _then;

/// Create a copy of ProviderStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? supported = null,Object? passwordsEnabled = null,Object? passkeysEnabled = null,Object? passkeysSupported = null,Object? outdatedSystem = freezed,}) {
  return _then(_ProviderStatus(
supported: null == supported ? _self.supported : supported // ignore: cast_nullable_to_non_nullable
as bool,passwordsEnabled: null == passwordsEnabled ? _self.passwordsEnabled : passwordsEnabled // ignore: cast_nullable_to_non_nullable
as bool,passkeysEnabled: null == passkeysEnabled ? _self.passkeysEnabled : passkeysEnabled // ignore: cast_nullable_to_non_nullable
as bool,passkeysSupported: null == passkeysSupported ? _self.passkeysSupported : passkeysSupported // ignore: cast_nullable_to_non_nullable
as bool,outdatedSystem: freezed == outdatedSystem ? _self.outdatedSystem : outdatedSystem // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
