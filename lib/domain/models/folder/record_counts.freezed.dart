// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'record_counts.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecordCounts {

 int get folders; int get items;
/// Create a copy of RecordCounts
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecordCountsCopyWith<RecordCounts> get copyWith => _$RecordCountsCopyWithImpl<RecordCounts>(this as RecordCounts, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RecordCounts;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecordCounts&&(identical(other.folders, _this.folders) || other.folders == _this.folders)&&(identical(other.items, _this.items) || other.items == _this.items));
}


@override
int get hashCode {
  final _this = this as RecordCounts;
  return Object.hash(runtimeType,_this.folders,_this.items);
}

@override
String toString() {
  final _this = this as RecordCounts;
  return 'RecordCounts(folders: ${_this.folders}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $RecordCountsCopyWith<$Res>  {
  factory $RecordCountsCopyWith(RecordCounts value, $Res Function(RecordCounts) _then) = _$RecordCountsCopyWithImpl;
@useResult
$Res call({
 int folders, int items
});




}
/// @nodoc
class _$RecordCountsCopyWithImpl<$Res>
    implements $RecordCountsCopyWith<$Res> {
  _$RecordCountsCopyWithImpl(this._self, this._then);

  final RecordCounts _self;
  final $Res Function(RecordCounts) _then;

/// Create a copy of RecordCounts
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? folders = null,Object? items = null,}) {
  return _then(RecordCounts(
folders: null == folders ? _self.folders : folders // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RecordCounts].
extension RecordCountsPatterns on RecordCounts {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecordCounts value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecordCounts() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecordCounts value)  $default,){
final _that = this;
switch (_that) {
case _RecordCounts():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecordCounts value)?  $default,){
final _that = this;
switch (_that) {
case _RecordCounts() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int folders,  int items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecordCounts() when $default != null:
return $default(_that.folders,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int folders,  int items)  $default,) {final _that = this;
switch (_that) {
case _RecordCounts():
return $default(_that.folders,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int folders,  int items)?  $default,) {final _that = this;
switch (_that) {
case _RecordCounts() when $default != null:
return $default(_that.folders,_that.items);case _:
  return null;

}
}

}

/// @nodoc


class _RecordCounts implements RecordCounts {
  const _RecordCounts({required this.folders, required this.items});
  

@override final  int folders;
@override final  int items;

/// Create a copy of RecordCounts
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecordCountsCopyWith<_RecordCounts> get copyWith => __$RecordCountsCopyWithImpl<_RecordCounts>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecordCounts&&(identical(other.folders, folders) || other.folders == folders)&&(identical(other.items, items) || other.items == items));
}


@override
int get hashCode {
    return Object.hash(runtimeType,folders,items);
}

@override
String toString() {
    return 'RecordCounts(folders: $folders, items: $items)';
}


}

/// @nodoc
abstract mixin class _$RecordCountsCopyWith<$Res> implements $RecordCountsCopyWith<$Res> {
  factory _$RecordCountsCopyWith(_RecordCounts value, $Res Function(_RecordCounts) _then) = __$RecordCountsCopyWithImpl;
@override @useResult
$Res call({
 int folders, int items
});




}
/// @nodoc
class __$RecordCountsCopyWithImpl<$Res>
    implements _$RecordCountsCopyWith<$Res> {
  __$RecordCountsCopyWithImpl(this._self, this._then);

  final _RecordCounts _self;
  final $Res Function(_RecordCounts) _then;

/// Create a copy of RecordCounts
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? folders = null,Object? items = null,}) {
  return _then(_RecordCounts(
folders: null == folders ? _self.folders : folders // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
