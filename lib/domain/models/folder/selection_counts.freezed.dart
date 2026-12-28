// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'selection_counts.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SelectionCounts {

/// The top-most selected folders.
 int get folders;/// The names of those folders, in tree order.
 List<String> get folderNames;/// Folders inside them.
 int get subfolders;/// Every item, including [itemsInside].
 int get items;/// Items inside the selected folders.
 int get itemsInside;
/// Create a copy of SelectionCounts
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SelectionCountsCopyWith<SelectionCounts> get copyWith => _$SelectionCountsCopyWithImpl<SelectionCounts>(this as SelectionCounts, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SelectionCounts;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SelectionCounts&&(identical(other.folders, _this.folders) || other.folders == _this.folders)&&const DeepCollectionEquality().equals(other.folderNames, _this.folderNames)&&(identical(other.subfolders, _this.subfolders) || other.subfolders == _this.subfolders)&&(identical(other.items, _this.items) || other.items == _this.items)&&(identical(other.itemsInside, _this.itemsInside) || other.itemsInside == _this.itemsInside));
}


@override
int get hashCode {
  final _this = this as SelectionCounts;
  return Object.hash(runtimeType,_this.folders,const DeepCollectionEquality().hash(_this.folderNames),_this.subfolders,_this.items,_this.itemsInside);
}

@override
String toString() {
  final _this = this as SelectionCounts;
  return 'SelectionCounts(folders: ${_this.folders}, folderNames: ${_this.folderNames}, subfolders: ${_this.subfolders}, items: ${_this.items}, itemsInside: ${_this.itemsInside})';
}


}

/// @nodoc
abstract mixin class $SelectionCountsCopyWith<$Res>  {
  factory $SelectionCountsCopyWith(SelectionCounts value, $Res Function(SelectionCounts) _then) = _$SelectionCountsCopyWithImpl;
@useResult
$Res call({
 int folders, List<String> folderNames, int subfolders, int items, int itemsInside
});




}
/// @nodoc
class _$SelectionCountsCopyWithImpl<$Res>
    implements $SelectionCountsCopyWith<$Res> {
  _$SelectionCountsCopyWithImpl(this._self, this._then);

  final SelectionCounts _self;
  final $Res Function(SelectionCounts) _then;

/// Create a copy of SelectionCounts
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? folders = null,Object? folderNames = null,Object? subfolders = null,Object? items = null,Object? itemsInside = null,}) {
  return _then(SelectionCounts(
folders: null == folders ? _self.folders : folders // ignore: cast_nullable_to_non_nullable
as int,folderNames: null == folderNames ? _self.folderNames : folderNames // ignore: cast_nullable_to_non_nullable
as List<String>,subfolders: null == subfolders ? _self.subfolders : subfolders // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as int,itemsInside: null == itemsInside ? _self.itemsInside : itemsInside // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SelectionCounts].
extension SelectionCountsPatterns on SelectionCounts {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SelectionCounts value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SelectionCounts() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SelectionCounts value)  $default,){
final _that = this;
switch (_that) {
case _SelectionCounts():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SelectionCounts value)?  $default,){
final _that = this;
switch (_that) {
case _SelectionCounts() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int folders,  List<String> folderNames,  int subfolders,  int items,  int itemsInside)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SelectionCounts() when $default != null:
return $default(_that.folders,_that.folderNames,_that.subfolders,_that.items,_that.itemsInside);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int folders,  List<String> folderNames,  int subfolders,  int items,  int itemsInside)  $default,) {final _that = this;
switch (_that) {
case _SelectionCounts():
return $default(_that.folders,_that.folderNames,_that.subfolders,_that.items,_that.itemsInside);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int folders,  List<String> folderNames,  int subfolders,  int items,  int itemsInside)?  $default,) {final _that = this;
switch (_that) {
case _SelectionCounts() when $default != null:
return $default(_that.folders,_that.folderNames,_that.subfolders,_that.items,_that.itemsInside);case _:
  return null;

}
}

}

/// @nodoc


class _SelectionCounts implements SelectionCounts {
  const _SelectionCounts({required this.folders, required  List<String> folderNames, required this.subfolders, required this.items, required this.itemsInside}): _folderNames = folderNames;
  

/// The top-most selected folders.
@override final  int folders;
/// The names of those folders, in tree order.
 final  List<String> _folderNames;
/// The names of those folders, in tree order.
@override List<String> get folderNames {
  if (_folderNames is EqualUnmodifiableListView) return _folderNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_folderNames);
}

/// Folders inside them.
@override final  int subfolders;
/// Every item, including [itemsInside].
@override final  int items;
/// Items inside the selected folders.
@override final  int itemsInside;

/// Create a copy of SelectionCounts
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SelectionCountsCopyWith<_SelectionCounts> get copyWith => __$SelectionCountsCopyWithImpl<_SelectionCounts>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SelectionCounts&&(identical(other.folders, folders) || other.folders == folders)&&const DeepCollectionEquality().equals(other.folderNames, _folderNames)&&(identical(other.subfolders, subfolders) || other.subfolders == subfolders)&&(identical(other.items, items) || other.items == items)&&(identical(other.itemsInside, itemsInside) || other.itemsInside == itemsInside));
}


@override
int get hashCode {
    return Object.hash(runtimeType,folders,const DeepCollectionEquality().hash(_folderNames),subfolders,items,itemsInside);
}

@override
String toString() {
    return 'SelectionCounts(folders: $folders, folderNames: $folderNames, subfolders: $subfolders, items: $items, itemsInside: $itemsInside)';
}


}

/// @nodoc
abstract mixin class _$SelectionCountsCopyWith<$Res> implements $SelectionCountsCopyWith<$Res> {
  factory _$SelectionCountsCopyWith(_SelectionCounts value, $Res Function(_SelectionCounts) _then) = __$SelectionCountsCopyWithImpl;
@override @useResult
$Res call({
 int folders, List<String> folderNames, int subfolders, int items, int itemsInside
});




}
/// @nodoc
class __$SelectionCountsCopyWithImpl<$Res>
    implements _$SelectionCountsCopyWith<$Res> {
  __$SelectionCountsCopyWithImpl(this._self, this._then);

  final _SelectionCounts _self;
  final $Res Function(_SelectionCounts) _then;

/// Create a copy of SelectionCounts
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? folders = null,Object? folderNames = null,Object? subfolders = null,Object? items = null,Object? itemsInside = null,}) {
  return _then(_SelectionCounts(
folders: null == folders ? _self.folders : folders // ignore: cast_nullable_to_non_nullable
as int,folderNames: null == folderNames ? _self._folderNames : folderNames // ignore: cast_nullable_to_non_nullable
as List<String>,subfolders: null == subfolders ? _self.subfolders : subfolders // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as int,itemsInside: null == itemsInside ? _self.itemsInside : itemsInside // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
