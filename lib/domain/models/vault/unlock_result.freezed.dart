// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'unlock_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UnlockResult {

/// Records that couldn't be opened. The rest of the vault works.
 List<String> get damagedIds;
/// Create a copy of UnlockResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnlockResultCopyWith<UnlockResult> get copyWith => _$UnlockResultCopyWithImpl<UnlockResult>(this as UnlockResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UnlockResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnlockResult&&const DeepCollectionEquality().equals(other.damagedIds, _this.damagedIds));
}


@override
int get hashCode {
  final _this = this as UnlockResult;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.damagedIds));
}

@override
String toString() {
  final _this = this as UnlockResult;
  return 'UnlockResult(damagedIds: ${_this.damagedIds})';
}


}

/// @nodoc
abstract mixin class $UnlockResultCopyWith<$Res>  {
  factory $UnlockResultCopyWith(UnlockResult value, $Res Function(UnlockResult) _then) = _$UnlockResultCopyWithImpl;
@useResult
$Res call({
 List<String> damagedIds
});




}
/// @nodoc
class _$UnlockResultCopyWithImpl<$Res>
    implements $UnlockResultCopyWith<$Res> {
  _$UnlockResultCopyWithImpl(this._self, this._then);

  final UnlockResult _self;
  final $Res Function(UnlockResult) _then;

/// Create a copy of UnlockResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? damagedIds = null,}) {
  return _then(UnlockResult(
damagedIds: null == damagedIds ? _self.damagedIds : damagedIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [UnlockResult].
extension UnlockResultPatterns on UnlockResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UnlockResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UnlockResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UnlockResult value)  $default,){
final _that = this;
switch (_that) {
case _UnlockResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UnlockResult value)?  $default,){
final _that = this;
switch (_that) {
case _UnlockResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> damagedIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UnlockResult() when $default != null:
return $default(_that.damagedIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> damagedIds)  $default,) {final _that = this;
switch (_that) {
case _UnlockResult():
return $default(_that.damagedIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> damagedIds)?  $default,) {final _that = this;
switch (_that) {
case _UnlockResult() when $default != null:
return $default(_that.damagedIds);case _:
  return null;

}
}

}

/// @nodoc


class _UnlockResult extends UnlockResult {
  const _UnlockResult({required  List<String> damagedIds}): _damagedIds = damagedIds,super._();
  

/// Records that couldn't be opened. The rest of the vault works.
 final  List<String> _damagedIds;
/// Records that couldn't be opened. The rest of the vault works.
@override List<String> get damagedIds {
  if (_damagedIds is EqualUnmodifiableListView) return _damagedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_damagedIds);
}


/// Create a copy of UnlockResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnlockResultCopyWith<_UnlockResult> get copyWith => __$UnlockResultCopyWithImpl<_UnlockResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UnlockResult&&const DeepCollectionEquality().equals(other.damagedIds, _damagedIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_damagedIds));
}

@override
String toString() {
    return 'UnlockResult(damagedIds: $damagedIds)';
}


}

/// @nodoc
abstract mixin class _$UnlockResultCopyWith<$Res> implements $UnlockResultCopyWith<$Res> {
  factory _$UnlockResultCopyWith(_UnlockResult value, $Res Function(_UnlockResult) _then) = __$UnlockResultCopyWithImpl;
@override @useResult
$Res call({
 List<String> damagedIds
});




}
/// @nodoc
class __$UnlockResultCopyWithImpl<$Res>
    implements _$UnlockResultCopyWith<$Res> {
  __$UnlockResultCopyWithImpl(this._self, this._then);

  final _UnlockResult _self;
  final $Res Function(_UnlockResult) _then;

/// Create a copy of UnlockResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? damagedIds = null,}) {
  return _then(_UnlockResult(
damagedIds: null == damagedIds ? _self._damagedIds : damagedIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
