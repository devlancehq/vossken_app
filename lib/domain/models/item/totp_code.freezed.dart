// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'totp_code.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TotpCode {

 String get code;/// Seconds until the code changes.
 int get remaining;
/// Create a copy of TotpCode
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TotpCodeCopyWith<TotpCode> get copyWith => _$TotpCodeCopyWithImpl<TotpCode>(this as TotpCode, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TotpCode;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TotpCode&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.remaining, _this.remaining) || other.remaining == _this.remaining));
}


@override
int get hashCode {
  final _this = this as TotpCode;
  return Object.hash(runtimeType,_this.code,_this.remaining);
}



}

/// @nodoc
abstract mixin class $TotpCodeCopyWith<$Res>  {
  factory $TotpCodeCopyWith(TotpCode value, $Res Function(TotpCode) _then) = _$TotpCodeCopyWithImpl;
@useResult
$Res call({
 String code, int remaining
});




}
/// @nodoc
class _$TotpCodeCopyWithImpl<$Res>
    implements $TotpCodeCopyWith<$Res> {
  _$TotpCodeCopyWithImpl(this._self, this._then);

  final TotpCode _self;
  final $Res Function(TotpCode) _then;

/// Create a copy of TotpCode
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? remaining = null,}) {
  return _then(TotpCode(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TotpCode].
extension TotpCodePatterns on TotpCode {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TotpCode value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TotpCode() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TotpCode value)  $default,){
final _that = this;
switch (_that) {
case _TotpCode():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TotpCode value)?  $default,){
final _that = this;
switch (_that) {
case _TotpCode() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  int remaining)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TotpCode() when $default != null:
return $default(_that.code,_that.remaining);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  int remaining)  $default,) {final _that = this;
switch (_that) {
case _TotpCode():
return $default(_that.code,_that.remaining);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  int remaining)?  $default,) {final _that = this;
switch (_that) {
case _TotpCode() when $default != null:
return $default(_that.code,_that.remaining);case _:
  return null;

}
}

}

/// @nodoc


class _TotpCode implements TotpCode {
  const _TotpCode({required this.code, required this.remaining});
  

@override final  String code;
/// Seconds until the code changes.
@override final  int remaining;

/// Create a copy of TotpCode
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TotpCodeCopyWith<_TotpCode> get copyWith => __$TotpCodeCopyWithImpl<_TotpCode>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TotpCode&&(identical(other.code, code) || other.code == code)&&(identical(other.remaining, remaining) || other.remaining == remaining));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,remaining);
}



}

/// @nodoc
abstract mixin class _$TotpCodeCopyWith<$Res> implements $TotpCodeCopyWith<$Res> {
  factory _$TotpCodeCopyWith(_TotpCode value, $Res Function(_TotpCode) _then) = __$TotpCodeCopyWithImpl;
@override @useResult
$Res call({
 String code, int remaining
});




}
/// @nodoc
class __$TotpCodeCopyWithImpl<$Res>
    implements _$TotpCodeCopyWith<$Res> {
  __$TotpCodeCopyWithImpl(this._self, this._then);

  final _TotpCode _self;
  final $Res Function(_TotpCode) _then;

/// Create a copy of TotpCode
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? remaining = null,}) {
  return _then(_TotpCode(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
