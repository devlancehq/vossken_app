// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'import_progress.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ImportProgress {

 ImportStep get step; int get done; int get total;
/// Create a copy of ImportProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportProgressCopyWith<ImportProgress> get copyWith => _$ImportProgressCopyWithImpl<ImportProgress>(this as ImportProgress, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ImportProgress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportProgress&&(identical(other.step, _this.step) || other.step == _this.step)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.total, _this.total) || other.total == _this.total));
}


@override
int get hashCode {
  final _this = this as ImportProgress;
  return Object.hash(runtimeType,_this.step,_this.done,_this.total);
}

@override
String toString() {
  final _this = this as ImportProgress;
  return 'ImportProgress(step: ${_this.step}, done: ${_this.done}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $ImportProgressCopyWith<$Res>  {
  factory $ImportProgressCopyWith(ImportProgress value, $Res Function(ImportProgress) _then) = _$ImportProgressCopyWithImpl;
@useResult
$Res call({
 ImportStep step, int done, int total
});




}
/// @nodoc
class _$ImportProgressCopyWithImpl<$Res>
    implements $ImportProgressCopyWith<$Res> {
  _$ImportProgressCopyWithImpl(this._self, this._then);

  final ImportProgress _self;
  final $Res Function(ImportProgress) _then;

/// Create a copy of ImportProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? step = null,Object? done = null,Object? total = null,}) {
  return _then(ImportProgress(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as ImportStep,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ImportProgress].
extension ImportProgressPatterns on ImportProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImportProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImportProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImportProgress value)  $default,){
final _that = this;
switch (_that) {
case _ImportProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImportProgress value)?  $default,){
final _that = this;
switch (_that) {
case _ImportProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ImportStep step,  int done,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImportProgress() when $default != null:
return $default(_that.step,_that.done,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ImportStep step,  int done,  int total)  $default,) {final _that = this;
switch (_that) {
case _ImportProgress():
return $default(_that.step,_that.done,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ImportStep step,  int done,  int total)?  $default,) {final _that = this;
switch (_that) {
case _ImportProgress() when $default != null:
return $default(_that.step,_that.done,_that.total);case _:
  return null;

}
}

}

/// @nodoc


class _ImportProgress implements ImportProgress {
  const _ImportProgress({required this.step, required this.done, required this.total});
  

@override final  ImportStep step;
@override final  int done;
@override final  int total;

/// Create a copy of ImportProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImportProgressCopyWith<_ImportProgress> get copyWith => __$ImportProgressCopyWithImpl<_ImportProgress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImportProgress&&(identical(other.step, step) || other.step == step)&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total));
}


@override
int get hashCode {
    return Object.hash(runtimeType,step,done,total);
}

@override
String toString() {
    return 'ImportProgress(step: $step, done: $done, total: $total)';
}


}

/// @nodoc
abstract mixin class _$ImportProgressCopyWith<$Res> implements $ImportProgressCopyWith<$Res> {
  factory _$ImportProgressCopyWith(_ImportProgress value, $Res Function(_ImportProgress) _then) = __$ImportProgressCopyWithImpl;
@override @useResult
$Res call({
 ImportStep step, int done, int total
});




}
/// @nodoc
class __$ImportProgressCopyWithImpl<$Res>
    implements _$ImportProgressCopyWith<$Res> {
  __$ImportProgressCopyWithImpl(this._self, this._then);

  final _ImportProgress _self;
  final $Res Function(_ImportProgress) _then;

/// Create a copy of ImportProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? step = null,Object? done = null,Object? total = null,}) {
  return _then(_ImportProgress(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as ImportStep,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
