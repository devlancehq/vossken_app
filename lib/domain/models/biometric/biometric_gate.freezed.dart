// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'biometric_gate.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BiometricGate {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BiometricGate);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BiometricGate()';
}


}

/// @nodoc
class $BiometricGateCopyWith<$Res>  {
$BiometricGateCopyWith(BiometricGate _, $Res Function(BiometricGate) __);
}


/// Adds pattern-matching-related methods to [BiometricGate].
extension BiometricGatePatterns on BiometricGate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BiometricOff value)?  off,TResult Function( BiometricReady value)?  ready,TResult Function( BiometricPasswordRequired value)?  passwordRequired,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BiometricOff() when off != null:
return off(_that);case BiometricReady() when ready != null:
return ready(_that);case BiometricPasswordRequired() when passwordRequired != null:
return passwordRequired(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BiometricOff value)  off,required TResult Function( BiometricReady value)  ready,required TResult Function( BiometricPasswordRequired value)  passwordRequired,}){
final _that = this;
switch (_that) {
case BiometricOff():
return off(_that);case BiometricReady():
return ready(_that);case BiometricPasswordRequired():
return passwordRequired(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BiometricOff value)?  off,TResult? Function( BiometricReady value)?  ready,TResult? Function( BiometricPasswordRequired value)?  passwordRequired,}){
final _that = this;
switch (_that) {
case BiometricOff() when off != null:
return off(_that);case BiometricReady() when ready != null:
return ready(_that);case BiometricPasswordRequired() when passwordRequired != null:
return passwordRequired(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  off,TResult Function()?  ready,TResult Function( BiometricReason reason)?  passwordRequired,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BiometricOff() when off != null:
return off();case BiometricReady() when ready != null:
return ready();case BiometricPasswordRequired() when passwordRequired != null:
return passwordRequired(_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  off,required TResult Function()  ready,required TResult Function( BiometricReason reason)  passwordRequired,}) {final _that = this;
switch (_that) {
case BiometricOff():
return off();case BiometricReady():
return ready();case BiometricPasswordRequired():
return passwordRequired(_that.reason);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  off,TResult? Function()?  ready,TResult? Function( BiometricReason reason)?  passwordRequired,}) {final _that = this;
switch (_that) {
case BiometricOff() when off != null:
return off();case BiometricReady() when ready != null:
return ready();case BiometricPasswordRequired() when passwordRequired != null:
return passwordRequired(_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class BiometricOff implements BiometricGate {
  const BiometricOff();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BiometricOff);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BiometricGate.off()';
}


}




/// @nodoc


class BiometricReady implements BiometricGate {
  const BiometricReady();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BiometricReady);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BiometricGate.ready()';
}


}




/// @nodoc


class BiometricPasswordRequired implements BiometricGate {
  const BiometricPasswordRequired(this.reason);
  

 final  BiometricReason reason;

/// Create a copy of BiometricGate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BiometricPasswordRequiredCopyWith<BiometricPasswordRequired> get copyWith => _$BiometricPasswordRequiredCopyWithImpl<BiometricPasswordRequired>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BiometricPasswordRequired&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'BiometricGate.passwordRequired(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $BiometricPasswordRequiredCopyWith<$Res> implements $BiometricGateCopyWith<$Res> {
  factory $BiometricPasswordRequiredCopyWith(BiometricPasswordRequired value, $Res Function(BiometricPasswordRequired) _then) = _$BiometricPasswordRequiredCopyWithImpl;
@useResult
$Res call({
 BiometricReason reason
});




}
/// @nodoc
class _$BiometricPasswordRequiredCopyWithImpl<$Res>
    implements $BiometricPasswordRequiredCopyWith<$Res> {
  _$BiometricPasswordRequiredCopyWithImpl(this._self, this._then);

  final BiometricPasswordRequired _self;
  final $Res Function(BiometricPasswordRequired) _then;

/// Create a copy of BiometricGate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(BiometricPasswordRequired(
null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as BiometricReason,
  ));
}


}

// dart format on
