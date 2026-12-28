// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'duplicate_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DuplicateResult {

 String get id;/// Passkeys are never copied.
 int get skippedPasskeys;/// Fields written by a newer version.
 int get skippedUnknown;
/// Create a copy of DuplicateResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DuplicateResultCopyWith<DuplicateResult> get copyWith => _$DuplicateResultCopyWithImpl<DuplicateResult>(this as DuplicateResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DuplicateResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DuplicateResult&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.skippedPasskeys, _this.skippedPasskeys) || other.skippedPasskeys == _this.skippedPasskeys)&&(identical(other.skippedUnknown, _this.skippedUnknown) || other.skippedUnknown == _this.skippedUnknown));
}


@override
int get hashCode {
  final _this = this as DuplicateResult;
  return Object.hash(runtimeType,_this.id,_this.skippedPasskeys,_this.skippedUnknown);
}

@override
String toString() {
  final _this = this as DuplicateResult;
  return 'DuplicateResult(id: ${_this.id}, skippedPasskeys: ${_this.skippedPasskeys}, skippedUnknown: ${_this.skippedUnknown})';
}


}

/// @nodoc
abstract mixin class $DuplicateResultCopyWith<$Res>  {
  factory $DuplicateResultCopyWith(DuplicateResult value, $Res Function(DuplicateResult) _then) = _$DuplicateResultCopyWithImpl;
@useResult
$Res call({
 String id, int skippedPasskeys, int skippedUnknown
});




}
/// @nodoc
class _$DuplicateResultCopyWithImpl<$Res>
    implements $DuplicateResultCopyWith<$Res> {
  _$DuplicateResultCopyWithImpl(this._self, this._then);

  final DuplicateResult _self;
  final $Res Function(DuplicateResult) _then;

/// Create a copy of DuplicateResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? skippedPasskeys = null,Object? skippedUnknown = null,}) {
  return _then(DuplicateResult(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,skippedPasskeys: null == skippedPasskeys ? _self.skippedPasskeys : skippedPasskeys // ignore: cast_nullable_to_non_nullable
as int,skippedUnknown: null == skippedUnknown ? _self.skippedUnknown : skippedUnknown // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DuplicateResult].
extension DuplicateResultPatterns on DuplicateResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DuplicateResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DuplicateResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DuplicateResult value)  $default,){
final _that = this;
switch (_that) {
case _DuplicateResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DuplicateResult value)?  $default,){
final _that = this;
switch (_that) {
case _DuplicateResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int skippedPasskeys,  int skippedUnknown)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DuplicateResult() when $default != null:
return $default(_that.id,_that.skippedPasskeys,_that.skippedUnknown);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int skippedPasskeys,  int skippedUnknown)  $default,) {final _that = this;
switch (_that) {
case _DuplicateResult():
return $default(_that.id,_that.skippedPasskeys,_that.skippedUnknown);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int skippedPasskeys,  int skippedUnknown)?  $default,) {final _that = this;
switch (_that) {
case _DuplicateResult() when $default != null:
return $default(_that.id,_that.skippedPasskeys,_that.skippedUnknown);case _:
  return null;

}
}

}

/// @nodoc


class _DuplicateResult extends DuplicateResult {
  const _DuplicateResult({required this.id, required this.skippedPasskeys, required this.skippedUnknown}): super._();
  

@override final  String id;
/// Passkeys are never copied.
@override final  int skippedPasskeys;
/// Fields written by a newer version.
@override final  int skippedUnknown;

/// Create a copy of DuplicateResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DuplicateResultCopyWith<_DuplicateResult> get copyWith => __$DuplicateResultCopyWithImpl<_DuplicateResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DuplicateResult&&(identical(other.id, id) || other.id == id)&&(identical(other.skippedPasskeys, skippedPasskeys) || other.skippedPasskeys == skippedPasskeys)&&(identical(other.skippedUnknown, skippedUnknown) || other.skippedUnknown == skippedUnknown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,skippedPasskeys,skippedUnknown);
}

@override
String toString() {
    return 'DuplicateResult(id: $id, skippedPasskeys: $skippedPasskeys, skippedUnknown: $skippedUnknown)';
}


}

/// @nodoc
abstract mixin class _$DuplicateResultCopyWith<$Res> implements $DuplicateResultCopyWith<$Res> {
  factory _$DuplicateResultCopyWith(_DuplicateResult value, $Res Function(_DuplicateResult) _then) = __$DuplicateResultCopyWithImpl;
@override @useResult
$Res call({
 String id, int skippedPasskeys, int skippedUnknown
});




}
/// @nodoc
class __$DuplicateResultCopyWithImpl<$Res>
    implements _$DuplicateResultCopyWith<$Res> {
  __$DuplicateResultCopyWithImpl(this._self, this._then);

  final _DuplicateResult _self;
  final $Res Function(_DuplicateResult) _then;

/// Create a copy of DuplicateResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? skippedPasskeys = null,Object? skippedUnknown = null,}) {
  return _then(_DuplicateResult(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,skippedPasskeys: null == skippedPasskeys ? _self.skippedPasskeys : skippedPasskeys // ignore: cast_nullable_to_non_nullable
as int,skippedUnknown: null == skippedUnknown ? _self.skippedUnknown : skippedUnknown // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
