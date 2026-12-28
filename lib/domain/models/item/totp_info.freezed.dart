// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'totp_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TotpInfo {

 TotpAlgorithm get algorithm; int get digits;/// In seconds.
 int get period;
/// Create a copy of TotpInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TotpInfoCopyWith<TotpInfo> get copyWith => _$TotpInfoCopyWithImpl<TotpInfo>(this as TotpInfo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TotpInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TotpInfo&&(identical(other.algorithm, _this.algorithm) || other.algorithm == _this.algorithm)&&(identical(other.digits, _this.digits) || other.digits == _this.digits)&&(identical(other.period, _this.period) || other.period == _this.period));
}


@override
int get hashCode {
  final _this = this as TotpInfo;
  return Object.hash(runtimeType,_this.algorithm,_this.digits,_this.period);
}

@override
String toString() {
  final _this = this as TotpInfo;
  return 'TotpInfo(algorithm: ${_this.algorithm}, digits: ${_this.digits}, period: ${_this.period})';
}


}

/// @nodoc
abstract mixin class $TotpInfoCopyWith<$Res>  {
  factory $TotpInfoCopyWith(TotpInfo value, $Res Function(TotpInfo) _then) = _$TotpInfoCopyWithImpl;
@useResult
$Res call({
 TotpAlgorithm algorithm, int digits, int period
});




}
/// @nodoc
class _$TotpInfoCopyWithImpl<$Res>
    implements $TotpInfoCopyWith<$Res> {
  _$TotpInfoCopyWithImpl(this._self, this._then);

  final TotpInfo _self;
  final $Res Function(TotpInfo) _then;

/// Create a copy of TotpInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? algorithm = null,Object? digits = null,Object? period = null,}) {
  return _then(TotpInfo(
algorithm: null == algorithm ? _self.algorithm : algorithm // ignore: cast_nullable_to_non_nullable
as TotpAlgorithm,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as int,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TotpInfo].
extension TotpInfoPatterns on TotpInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TotpInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TotpInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TotpInfo value)  $default,){
final _that = this;
switch (_that) {
case _TotpInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TotpInfo value)?  $default,){
final _that = this;
switch (_that) {
case _TotpInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TotpAlgorithm algorithm,  int digits,  int period)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TotpInfo() when $default != null:
return $default(_that.algorithm,_that.digits,_that.period);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TotpAlgorithm algorithm,  int digits,  int period)  $default,) {final _that = this;
switch (_that) {
case _TotpInfo():
return $default(_that.algorithm,_that.digits,_that.period);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TotpAlgorithm algorithm,  int digits,  int period)?  $default,) {final _that = this;
switch (_that) {
case _TotpInfo() when $default != null:
return $default(_that.algorithm,_that.digits,_that.period);case _:
  return null;

}
}

}

/// @nodoc


class _TotpInfo implements TotpInfo {
  const _TotpInfo({required this.algorithm, required this.digits, required this.period});
  

@override final  TotpAlgorithm algorithm;
@override final  int digits;
/// In seconds.
@override final  int period;

/// Create a copy of TotpInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TotpInfoCopyWith<_TotpInfo> get copyWith => __$TotpInfoCopyWithImpl<_TotpInfo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TotpInfo&&(identical(other.algorithm, algorithm) || other.algorithm == algorithm)&&(identical(other.digits, digits) || other.digits == digits)&&(identical(other.period, period) || other.period == period));
}


@override
int get hashCode {
    return Object.hash(runtimeType,algorithm,digits,period);
}

@override
String toString() {
    return 'TotpInfo(algorithm: $algorithm, digits: $digits, period: $period)';
}


}

/// @nodoc
abstract mixin class _$TotpInfoCopyWith<$Res> implements $TotpInfoCopyWith<$Res> {
  factory _$TotpInfoCopyWith(_TotpInfo value, $Res Function(_TotpInfo) _then) = __$TotpInfoCopyWithImpl;
@override @useResult
$Res call({
 TotpAlgorithm algorithm, int digits, int period
});




}
/// @nodoc
class __$TotpInfoCopyWithImpl<$Res>
    implements _$TotpInfoCopyWith<$Res> {
  __$TotpInfoCopyWithImpl(this._self, this._then);

  final _TotpInfo _self;
  final $Res Function(_TotpInfo) _then;

/// Create a copy of TotpInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? algorithm = null,Object? digits = null,Object? period = null,}) {
  return _then(_TotpInfo(
algorithm: null == algorithm ? _self.algorithm : algorithm // ignore: cast_nullable_to_non_nullable
as TotpAlgorithm,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as int,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
