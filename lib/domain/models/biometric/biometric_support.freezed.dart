// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'biometric_support.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BiometricSupport {

 BiometricAvailability get availability; BiometricKind get kind;
/// Create a copy of BiometricSupport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BiometricSupportCopyWith<BiometricSupport> get copyWith => _$BiometricSupportCopyWithImpl<BiometricSupport>(this as BiometricSupport, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BiometricSupport;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BiometricSupport&&(identical(other.availability, _this.availability) || other.availability == _this.availability)&&(identical(other.kind, _this.kind) || other.kind == _this.kind));
}


@override
int get hashCode {
  final _this = this as BiometricSupport;
  return Object.hash(runtimeType,_this.availability,_this.kind);
}

@override
String toString() {
  final _this = this as BiometricSupport;
  return 'BiometricSupport(availability: ${_this.availability}, kind: ${_this.kind})';
}


}

/// @nodoc
abstract mixin class $BiometricSupportCopyWith<$Res>  {
  factory $BiometricSupportCopyWith(BiometricSupport value, $Res Function(BiometricSupport) _then) = _$BiometricSupportCopyWithImpl;
@useResult
$Res call({
 BiometricAvailability availability, BiometricKind kind
});




}
/// @nodoc
class _$BiometricSupportCopyWithImpl<$Res>
    implements $BiometricSupportCopyWith<$Res> {
  _$BiometricSupportCopyWithImpl(this._self, this._then);

  final BiometricSupport _self;
  final $Res Function(BiometricSupport) _then;

/// Create a copy of BiometricSupport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? availability = null,Object? kind = null,}) {
  return _then(BiometricSupport(
availability: null == availability ? _self.availability : availability // ignore: cast_nullable_to_non_nullable
as BiometricAvailability,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as BiometricKind,
  ));
}

}


/// Adds pattern-matching-related methods to [BiometricSupport].
extension BiometricSupportPatterns on BiometricSupport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BiometricSupport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BiometricSupport() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BiometricSupport value)  $default,){
final _that = this;
switch (_that) {
case _BiometricSupport():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BiometricSupport value)?  $default,){
final _that = this;
switch (_that) {
case _BiometricSupport() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BiometricAvailability availability,  BiometricKind kind)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BiometricSupport() when $default != null:
return $default(_that.availability,_that.kind);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BiometricAvailability availability,  BiometricKind kind)  $default,) {final _that = this;
switch (_that) {
case _BiometricSupport():
return $default(_that.availability,_that.kind);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BiometricAvailability availability,  BiometricKind kind)?  $default,) {final _that = this;
switch (_that) {
case _BiometricSupport() when $default != null:
return $default(_that.availability,_that.kind);case _:
  return null;

}
}

}

/// @nodoc


class _BiometricSupport implements BiometricSupport {
  const _BiometricSupport({this.availability = BiometricAvailability.unavailable, this.kind = BiometricKind.other});
  

@override@JsonKey() final  BiometricAvailability availability;
@override@JsonKey() final  BiometricKind kind;

/// Create a copy of BiometricSupport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BiometricSupportCopyWith<_BiometricSupport> get copyWith => __$BiometricSupportCopyWithImpl<_BiometricSupport>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BiometricSupport&&(identical(other.availability, availability) || other.availability == availability)&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode {
    return Object.hash(runtimeType,availability,kind);
}

@override
String toString() {
    return 'BiometricSupport(availability: $availability, kind: $kind)';
}


}

/// @nodoc
abstract mixin class _$BiometricSupportCopyWith<$Res> implements $BiometricSupportCopyWith<$Res> {
  factory _$BiometricSupportCopyWith(_BiometricSupport value, $Res Function(_BiometricSupport) _then) = __$BiometricSupportCopyWithImpl;
@override @useResult
$Res call({
 BiometricAvailability availability, BiometricKind kind
});




}
/// @nodoc
class __$BiometricSupportCopyWithImpl<$Res>
    implements _$BiometricSupportCopyWith<$Res> {
  __$BiometricSupportCopyWithImpl(this._self, this._then);

  final _BiometricSupport _self;
  final $Res Function(_BiometricSupport) _then;

/// Create a copy of BiometricSupport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? availability = null,Object? kind = null,}) {
  return _then(_BiometricSupport(
availability: null == availability ? _self.availability : availability // ignore: cast_nullable_to_non_nullable
as BiometricAvailability,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as BiometricKind,
  ));
}


}

// dart format on
