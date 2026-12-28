// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'unlock_outcome.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UnlockOutcome {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnlockOutcome);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'UnlockOutcome()';
}


}

/// @nodoc
class $UnlockOutcomeCopyWith<$Res>  {
$UnlockOutcomeCopyWith(UnlockOutcome _, $Res Function(UnlockOutcome) __);
}


/// Adds pattern-matching-related methods to [UnlockOutcome].
extension UnlockOutcomePatterns on UnlockOutcome {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Unlocked value)?  unlocked,TResult Function( NeedsSecretKey value)?  needsSecretKey,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Unlocked() when unlocked != null:
return unlocked(_that);case NeedsSecretKey() when needsSecretKey != null:
return needsSecretKey(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Unlocked value)  unlocked,required TResult Function( NeedsSecretKey value)  needsSecretKey,}){
final _that = this;
switch (_that) {
case Unlocked():
return unlocked(_that);case NeedsSecretKey():
return needsSecretKey(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Unlocked value)?  unlocked,TResult? Function( NeedsSecretKey value)?  needsSecretKey,}){
final _that = this;
switch (_that) {
case Unlocked() when unlocked != null:
return unlocked(_that);case NeedsSecretKey() when needsSecretKey != null:
return needsSecretKey(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( UnlockResult result)?  unlocked,TResult Function( SecretKeyReason reason)?  needsSecretKey,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Unlocked() when unlocked != null:
return unlocked(_that.result);case NeedsSecretKey() when needsSecretKey != null:
return needsSecretKey(_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( UnlockResult result)  unlocked,required TResult Function( SecretKeyReason reason)  needsSecretKey,}) {final _that = this;
switch (_that) {
case Unlocked():
return unlocked(_that.result);case NeedsSecretKey():
return needsSecretKey(_that.reason);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( UnlockResult result)?  unlocked,TResult? Function( SecretKeyReason reason)?  needsSecretKey,}) {final _that = this;
switch (_that) {
case Unlocked() when unlocked != null:
return unlocked(_that.result);case NeedsSecretKey() when needsSecretKey != null:
return needsSecretKey(_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class Unlocked implements UnlockOutcome {
  const Unlocked(this.result);
  

 final  UnlockResult result;

/// Create a copy of UnlockOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnlockedCopyWith<Unlocked> get copyWith => _$UnlockedCopyWithImpl<Unlocked>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Unlocked&&(identical(other.result, result) || other.result == result));
}


@override
int get hashCode {
    return Object.hash(runtimeType,result);
}

@override
String toString() {
    return 'UnlockOutcome.unlocked(result: $result)';
}


}

/// @nodoc
abstract mixin class $UnlockedCopyWith<$Res> implements $UnlockOutcomeCopyWith<$Res> {
  factory $UnlockedCopyWith(Unlocked value, $Res Function(Unlocked) _then) = _$UnlockedCopyWithImpl;
@useResult
$Res call({
 UnlockResult result
});


$UnlockResultCopyWith<$Res> get result;

}
/// @nodoc
class _$UnlockedCopyWithImpl<$Res>
    implements $UnlockedCopyWith<$Res> {
  _$UnlockedCopyWithImpl(this._self, this._then);

  final Unlocked _self;
  final $Res Function(Unlocked) _then;

/// Create a copy of UnlockOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? result = null,}) {
  return _then(Unlocked(
null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as UnlockResult,
  ));
}

/// Create a copy of UnlockOutcome
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnlockResultCopyWith<$Res> get result {
  
  return $UnlockResultCopyWith<$Res>(_self.result, (value) {
    return _then(_self.copyWith(result: value));
  });
}
}

/// @nodoc


class NeedsSecretKey implements UnlockOutcome {
  const NeedsSecretKey(this.reason);
  

 final  SecretKeyReason reason;

/// Create a copy of UnlockOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NeedsSecretKeyCopyWith<NeedsSecretKey> get copyWith => _$NeedsSecretKeyCopyWithImpl<NeedsSecretKey>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NeedsSecretKey&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'UnlockOutcome.needsSecretKey(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $NeedsSecretKeyCopyWith<$Res> implements $UnlockOutcomeCopyWith<$Res> {
  factory $NeedsSecretKeyCopyWith(NeedsSecretKey value, $Res Function(NeedsSecretKey) _then) = _$NeedsSecretKeyCopyWithImpl;
@useResult
$Res call({
 SecretKeyReason reason
});




}
/// @nodoc
class _$NeedsSecretKeyCopyWithImpl<$Res>
    implements $NeedsSecretKeyCopyWith<$Res> {
  _$NeedsSecretKeyCopyWithImpl(this._self, this._then);

  final NeedsSecretKey _self;
  final $Res Function(NeedsSecretKey) _then;

/// Create a copy of UnlockOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(NeedsSecretKey(
null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as SecretKeyReason,
  ));
}


}

// dart format on
